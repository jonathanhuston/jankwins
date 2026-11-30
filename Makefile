LIBS = -I /opt/homebrew/include -L /opt/homebrew/lib -l SDL3 -l cairo

.PHONY: test shot

test:
	jank --module-path src:test run-main jankwins.test-runner

shot:
	mkdir -p target
	jank $(LIBS) --module-path src:dev run-main jankwins.shot
