.PHONY: test lint format check fmt clean

# Run tests headlessly (uses parsers found on the runtimepath or $TS_RTP_EXTRA)
test:
	nvim -l tests/run.lua

# Static analysis
lint:
	luacheck .

# Format code
format fmt:
	stylua .

# Verify formatting (for CI)
check:
	stylua --check .

clean:
	rm -f *.so
