LIBS = -I /opt/homebrew/include -L /opt/homebrew/lib -l SDL3 -l cairo

.PHONY: run build test shot smoke

run:
	jank $(LIBS) --module-path src run-main jankwins.main

build:
	jank $(LIBS) --module-path src -O2 --name jankwins compile jankwins.main

test:
	jank --module-path src:test run-main jankwins.test-runner

shot:
	mkdir -p target
	jank $(LIBS) --module-path src:dev run-main jankwins.shot

smoke:
	mkdir -p target
	jank $(LIBS) --module-path src:dev run-main jankwins.smoke
