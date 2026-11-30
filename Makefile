LIBS = -I /opt/homebrew/include -L /opt/homebrew/lib -l SDL3 -l cairo
APP = target/jankwins.app

.PHONY: run build app test shot smoke

run:
	jank $(LIBS) --module-path src run-main jankwins.main

build:
	jank $(LIBS) --module-path src -O2 --name jankwins compile jankwins.main

# A double-clickable bundle for this Mac. It still loads SDL3, cairo and jank's
# libc++ from Homebrew, so it is not something to hand to another machine.
app: build
	rm -rf $(APP)
	mkdir -p $(APP)/Contents/MacOS
	cp target/jankwins $(APP)/Contents/MacOS/
	cp packaging/Info.plist $(APP)/Contents/
	codesign --force --sign - $(APP)

test:
	jank --module-path src:test run-main jankwins.test-runner

shot:
	mkdir -p target
	jank $(LIBS) --module-path src:dev run-main jankwins.shot

smoke:
	mkdir -p target
	jank $(LIBS) --module-path src:dev run-main jankwins.smoke
