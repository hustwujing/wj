package framework

import (
	"flag"
	"fmt"
	"os"
)

type TestContextType struct {
	WJClientPath string
	WJServerPath string
	LogLevel     string
	Debug        bool
}

var TestContext TestContextType

// RegisterCommonFlags registers flags common to all e2e test suites.
// The flag set can be flag.CommandLine (if desired) or a custom
// flag set that then gets passed to viperconfig.ViperizeFlags.
//
// The other Register*Flags methods below can be used to add more
// test-specific flags. However, those settings then get added
// regardless whether the test is actually in the test suite.
func RegisterCommonFlags(flags *flag.FlagSet) {
	flags.StringVar(&TestContext.WJClientPath, "wjc-path", "../../bin/wjc", "The wj client binary to use.")
	flags.StringVar(&TestContext.WJServerPath, "wjs-path", "../../bin/wjs", "The wj server binary to use.")
	flags.StringVar(&TestContext.LogLevel, "log-level", "debug", "Log level.")
	flags.BoolVar(&TestContext.Debug, "debug", false, "Enable debug mode to print detail info.")
}

func ValidateTestContext(t *TestContextType) error {
	if t.WJClientPath == "" || t.WJServerPath == "" {
		return fmt.Errorf("wjc and wjs binary path can't be empty")
	}
	if _, err := os.Stat(t.WJClientPath); err != nil {
		return fmt.Errorf("load wjc-path error: %v", err)
	}
	if _, err := os.Stat(t.WJServerPath); err != nil {
		return fmt.Errorf("load wjs-path error: %v", err)
	}
	return nil
}
