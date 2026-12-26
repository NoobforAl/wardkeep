package main

import (
	"errors"
	"fmt"
	"os"
	goruntime "runtime"

	"github.com/spf13/cobra"

	"github.com/NoobforAl/wardkeep/server/install"
	"github.com/NoobforAl/wardkeep/server/manager"
)

// installOptions are the flags the install, uninstall and firewall commands share.
type installFlags struct {
	user, binDir, firewall string
	dryRun                 bool
}

func (f *installFlags) add(cmd *cobra.Command) {
	// The default user keeps the old project name: it owns the data folder of existing installs.
	cmd.Flags().StringVar(&f.user, "user", "omnitun", `user the service runs as ("root" to run as root)`)
	cmd.Flags().StringVar(&f.binDir, "bin-dir", "/usr/local/bin", "where the binary is installed")
	cmd.Flags().StringVar(&f.firewall, "firewall", "auto", "firewall manager: auto, ufw, firewalld or none")
	cmd.Flags().BoolVar(&f.dryRun, "dry-run", false, "only print what would be done")
}

// options turns the flags and the server's configuration into install options.
func (f *installFlags) options(global *options, needServer bool) (install.Options, error) {
	opts := install.Options{BinDir: f.binDir, DataDir: global.dataDir, Firewall: f.firewall}
	if f.user != "root" {
		opts.User = f.user
	}
	switch f.firewall {
	case "auto", "ufw", "firewalld", "none":
	default:
		return opts, fmt.Errorf("%w: --firewall must be auto, ufw, firewalld or none", manager.ErrInvalid)
	}
	exe, err := os.Executable()
	if err != nil {
		return opts, err
	}
	opts.Binary = exe
	opts.HostServers = hostServers(global)
	rules, err := global.manager().FirewallPorts()
	if err != nil {
		if needServer {
			return opts, err
		}
	}
	for _, r := range rules {
		opts.Ports = append(opts.Ports, install.Port{Port: r.Port, Proto: r.Proto, Purpose: r.Purpose})
	}
	return opts, nil
}

// run shows the plan, or runs it as root on Linux.
func (f *installFlags) run(plan install.Plan, runner install.Runner) error {
	if f.dryRun {
		install.Describe(plan, os.Stdout)
		return nil
	}
	if goruntime.GOOS != "linux" {
		return errors.New("installing as a service is supported on Linux only (add --dry-run to see the steps)")
	}
	if os.Geteuid() != 0 {
		return errors.New("run this as root (sudo wardkeep-server ...), or add --dry-run to see the steps")
	}
	if err := install.Execute(plan, runner, os.Stdout); err != nil {
		return err
	}
	for _, n := range plan.Notes {
		fmt.Printf("\n%s\n", n)
	}
	return nil
}

func newInstallCmd(global *options) *cobra.Command {
	var flags installFlags
	cmd := &cobra.Command{
		Use:   "install",
		Short: "Install as a systemd service and open the firewall (Linux, run as root)",
		Long: `Sets the server up as a service in one go:

  - creates a system user and locks the data directory down to it,
  - copies this binary to --bin-dir,
  - writes a hardened systemd unit and starts it now and at every boot,
  - opens the ports of the enabled protocols in ufw or firewalld.

Run "wardkeep-server init" first. Add --dry-run to see every step without
changing anything. If you change protocols or ports later, run
"wardkeep-server firewall" to open the new ones.`,
		Args: cobra.NoArgs,
		RunE: func(cmd *cobra.Command, args []string) error {
			opts, err := flags.options(global, true)
			if err != nil {
				return err
			}
			runner := install.ExecRunner{}
			plan, err := install.BuildPlan(opts, install.Detect(runner))
			if err != nil {
				return err
			}
			return flags.run(plan, runner)
		},
	}
	flags.add(cmd)
	return cmd
}

func newUninstallCmd(global *options) *cobra.Command {
	var flags installFlags
	cmd := &cobra.Command{
		Use:   "uninstall",
		Short: "Stop and remove the service and its firewall rules (keeps the data)",
		Args:  cobra.NoArgs,
		RunE: func(cmd *cobra.Command, args []string) error {
			opts, err := flags.options(global, false)
			if err != nil {
				return err
			}
			runner := install.ExecRunner{}
			return flags.run(install.BuildRemovalPlan(opts, install.Detect(runner)), runner)
		},
	}
	flags.add(cmd)
	return cmd
}

func newFirewallCmd(global *options) *cobra.Command {
	var flags installFlags
	cmd := &cobra.Command{
		Use:   "firewall",
		Short: "Open the ports the enabled protocols need in ufw or firewalld",
		Args:  cobra.NoArgs,
		RunE: func(cmd *cobra.Command, args []string) error {
			opts, err := flags.options(global, true)
			if err != nil {
				return err
			}
			runner := install.ExecRunner{}
			return flags.run(install.FirewallPlan(opts, install.Detect(runner)), runner)
		},
	}
	flags.add(cmd)
	cmd.Flags().Lookup("user").Hidden = true
	cmd.Flags().Lookup("bin-dir").Hidden = true
	return cmd
}

// hostServers reports whether a host-level protocol (AmneziaWG, DNSCrypt) is
// enabled on this server.
func hostServers(o *options) bool {
	protos, err := o.manager().Protocols()
	if err != nil {
		return false
	}
	for _, p := range protos {
		if p.Enabled && p.Host {
			return true
		}
	}
	return false
}
