LIBS = -I /opt/homebrew/include -L /opt/homebrew/lib -l SDL3 -l cairo

.PHONY: test

test:
	jank --module-path src:test run-main jankwins.test-runner
