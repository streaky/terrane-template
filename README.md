# Terrane Template

![A printing plate, two pieces that fit its empty slots, and a stack of pages with the same layout.](docs/assets/template-imprint.svg)

`streaky/template` turns templates into native [Terrane](https://github.com/streaky/terrane) renderers at build time. Ship a page and its partials inside your binary, then render them with fresh data on each call. For previews or files that change after deployment, the same engine can read and interpret templates at runtime.

[Try the demo](#render-your-first-page) · [Configure a build](docs/src/records/api/errors-and-compilation.yaml) · [Syntax and escaping](docs/src/records/guides/syntax-and-safety.yaml) · [Full reference](docs/src/manual.yaml)

## Render your first page

From the **template package root**, with `terrane` on your `PATH`:

```sh
terrane run demo
```

The first line of [the page template](demo/templates/page.html) is `<h1>{{ title }}</h1>`. The [demo application](demo/src/main.trn) assigns the text `Terrane <templates>` to `title`, then prints the rendered page. Its heading comes out as:

```html
<h1>Terrane &lt;templates&gt;</h1>
```

The rest of the page loops over people, includes a [person partial](demo/templates/person.html), and calls a Terrane widget. Terrane builds the template tool automatically; the compiled demo doesn’t need those source files at runtime.

## Choose when to render from source

- **Compile the templates you ship.** List entry templates or discover them with `--glob` in your [application manifest](demo/package.toml). The build follows their literal includes and generates a renderer for each file. Use the generated `make-template-engine` factory and call `fetch` by name. Compiled rendering is the default and never falls back to disk.
- **Read templates that can change.** Set a runtime search path and pass `'dynamic'` to `fetch` to reread a file for that call. For text already in memory, `render` parses the string directly. See the [engine reference](docs/src/records/api/template-engine.yaml) for mode selection and reusable parsed templates.

Both modes support interpolation, conditionals, loops, includes, and registered widgets. HTML and XML filenames select HTML escaping for interpolated values; plain-text filenames do not. Template authors and search roots are trusted. Widget output is inserted verbatim, so escape untrusted values for their destination context. See [syntax and safety](docs/src/records/guides/syntax-and-safety.yaml) before accepting external data.

[Testing and profiling](docs/development.md) · [MIT License](LICENSE)
