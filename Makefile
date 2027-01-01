CRYSTAL ?= crystal
.PHONY: build test demo grafico serve assets check clean
build:
	$(CRYSTAL) build src/main.cr -o bin/ara6159
test:
	$(CRYSTAL) spec
demo:
	./bin/ara6159 demo
grafico:
	./bin/ara6159 grafico assets/grafico.svg
serve:
	./bin/ara6159 serve
assets:
	python3 tools/make_assets.py
check:
	$(CRYSTAL) tool format --check src spec
	$(CRYSTAL) spec
	./bin/ara6159 demo
	./bin/ara6159 grafico /tmp/ara6159-grafico.svg
	diff assets/grafico.svg /tmp/ara6159-grafico.svg
	$(CRYSTAL) build src/main.cr -o /tmp/ara6159-bin
clean:
	rm -f bin/ara6159
