# Formea

Handwritten notebooks, engineering diagrams and an infinite whiteboard in one
app. Formea runs on the web, Android, iPhone, iPad and Mac from a single
Flutter codebase, with Windows and Linux projects included.

**[Open the app](https://www.formea.io)** (no account needed) ·
**[What it does](https://www.formea.io/home/)** ·
**[Watch the demo](https://youtu.be/3xMFXkyMZU4)**

Built for the **AWS Amplify your Ideas Competition**, category
`#personal-expression`.

![A UML class diagram in Formea, with the shape libraries on the left](images/diagram.webp)

<p>
  <img src="images/circuit.webp" width="49%" alt="A handwritten page about a voltage divider, with the circuit drawn next to the notes">
  <img src="images/notebook.webp" width="49%" alt="Handwritten biology notes on Cornell paper, with a drawing beside the text">
</p>

## What it does

- **Notebooks**: write by hand on paper templates, import a PDF and annotate it.
- **Diagrams**: UML, flowcharts, ER, networks and circuits, with connectors that
  route themselves around shapes.
- **Whiteboard**: sticky notes, ink, images and loose shapes on an infinite canvas.
- **Import and export**: draw.io and Mermaid in; PNG, SVG, PDF and draw.io out.
- **MCP server**: your own AI assistant can read, create and edit Formea files.
- **Works offline**: documents live on the device. An account is optional.
- **Formea+** (paid): cloud copy, sharing by link and AI actions.

## How it runs on AWS

![The browser opens the app from Amplify Hosting, signs in, reads and saves in Postgres, asks the API routes for AI and uploads files to Amazon S3](images/architecture.webp)

Writing, drawing and exporting happen in the browser. AWS Amplify delivers the
app, signs people in, stores cloud projects in Postgres and runs the API routes.
Pictures and PDFs go straight from the browser to Amazon S3 with presigned URLs.
Secret keys never reach the browser.

The **AWS Amplify skill from the AWS Agent Toolkit** guided the work of
connecting the web app to this backend:

| Decision | Where it ended up |
|---|---|
| How a browser signs in to a backend on another host | `app/lib/cloud/cloud_account.dart`, `app/lib/cloud/web_social_sign_in.dart` |
| Which origins the API routes trust | `cloud/lib/cors.ts`, tested in `cloud/test/cors.test.ts` |
| Which values are safe to ship to a browser | `app/lib/cloud/cloud_config.dart` |
| Security headers for the whole site | `cloud/lib/csp.ts`, tested in `cloud/test/csp.test.ts` |
| Browser uploads to a private bucket | `cloud/lib/assets_handler.ts`, `cloud/s3` |

## Where to look

| To see | Open |
|---|---|
| How a described diagram becomes editable shapes | `packages/board_ai/lib/src/ai_diagram.dart`, then `ai_layout.dart` beside it |
| What the server asks the AI model, and its limits | `cloud/lib/ai_handler.ts`, `cloud/migrations/20261212200000_ai_limits.sql` |
| How connectors find their way around shapes | `packages/board_core/lib/src/routing` |
| Handwriting, from the pen to the screen | `packages/board_core/lib/src/ink`, `packages/board_view/lib/src/render/stroke_paint.dart` |
| The dotted background, drawn in batches | `packages/board_view/lib/src/render/grid_painter.dart` |
| Import and export of draw.io files | `packages/board_io/lib/src/drawio` |
| Reading Mermaid text | `packages/board_ai/lib/src/mermaid` |
| One tab writes at a time | `app/lib/platform/tab_guard_web.dart` |
| The database: tables, limits and row level security | `cloud/migrations` |
| Every API route | `cloud/app/api`, with its logic in `cloud/lib` |

## Repository layout

| Path | Contents |
|---|---|
| `app` | The application: home, documents, menus and platform code |
| `packages/board_core` | Document model, operations, history, geometry, routing |
| `packages/board_shapes` | Shape definitions and libraries |
| `packages/board_editor` | Selection, tools, snapping and commands |
| `packages/board_io` | File format, import and export |
| `packages/board_ai` | Turns a described diagram into laid-out shapes |
| `packages/board_sync` | Sync engine |
| `packages/board_packs` | Bundled icon packs and their licences |
| `packages/board_view` | Rendering and the canvas widget |
| `packages/board_ui` | Toolbars, panels, inspector and pickers |
| `cloud` | Backend on AWS Amplify: sign-in, Postgres, API routes |
| `tools/board_mcp` | Local MCP server for a folder of `.formea` files |
| `tools/stencil_pack` | Builds icon packs from official vendor downloads |

## Run the app

Requires the Flutter SDK (Dart 3.10 or later).

```sh
flutter pub get
cd app
flutter run -d chrome    # or macos, windows, linux, or a connected device
```

Without any configuration the app runs fully on the device, with every cloud
feature hidden.

## Connect your AI assistant (MCP)

`tools/board_mcp` is a local MCP server. It gives an assistant such as Claude
tools to read, create and edit the `.formea` files of one folder. It needs no
account, touches nothing outside that folder, and keeps the previous version of
a document before every change.

```sh
cd tools/board_mcp
mkdir -p build
dart compile exe bin/board_mcp.dart -o build/formea-mcp
```

Add it to your MCP client:

```json
{
  "mcpServers": {
    "formea": {
      "command": "/absolute/path/to/formea-mcp",
      "args": ["--dir", "/absolute/path/to/your/folder"]
    }
  }
}
```

Then ask: "Draw the checkout of an online store in Formea", and open the file at
https://www.formea.io with File, Open.

## Tests

More than 5,000 automated tests cover the packages, the app and the backend.

```sh
cd packages/board_core && dart test     # same for the other pure Dart packages
cd packages/board_ui && flutter test    # same for board_view and app
cd cloud && npm ci && npm test
```

## Run your own backend

The backend is a Next.js project for AWS Amplify, with its Postgres schema in
`cloud/migrations`.

1. Put your own app name and your Google and Apple client identifiers in
   `cloud/amplify.jsonc`, your own site and backend addresses in
   `cloud/lib/cors.ts` and `cloud/lib/csp.ts`, and your own app identifiers in
   `cloud/lib/app_links.ts`.
2. Set the variables you need with `aws amplifygen3 var set <NAME>`, adding
   `--secret` for the secret ones:

| Variable | Secret | Needed for |
|---|---|---|
| `GOOGLE_CLIENT_SECRET`, `APPLE_CLIENT_SECRET` | yes | Google and Apple sign-in |
| `ANTHROPIC_API_KEY` | yes | AI actions |
| `AI_INSTRUCTIONS_CREATE`, `_COMPLETE`, `_ORGANIZE`, `_SHAPE` | no | Replacing the default AI instructions |
| `BUCKET_NAME`, `BUCKET_REGION` | no | Project files |
| `RC_SECRET_API_KEY`, `RC_WEBHOOK_AUTH` | yes | App store subscriptions |
| `DODO_API_KEY` | yes | Web subscriptions |
| `DODO_ENV`, `DODO_PRODUCT_MONTHLY`, `DODO_PRODUCT_YEARLY`, `DODO_RETURN_URL` | no | Web subscriptions |
| `FEEDBACK_REVIEW_TOKEN` | yes | Reading user feedback |

3. Build the web app and deploy:

```sh
cd app
flutter build web --release --wasm --no-web-resources-cdn \
  --dart-define=FORMEA_CLOUD_BACKEND=https://<your-backend> \
  --dart-define=FORMEA_CLOUD_KEY=<your-publishable-key> \
  --dart-define=FORMEA_CLOUD_SITE=https://<your-site> \
  --dart-define=FORMEA_GOOGLE_CLIENT_ID=<your-google-client-id>
cd ../cloud
npm ci
./scripts/assemble_web.sh
aws amplifygen3 deploy --env preview
```

The hosted service at formea.io uses its own AI instructions. The defaults here
are shorter and work with the same answer format.

## Security

Never commit keys: every secret is read from the environment. To report a
vulnerability, write to support@formea.io instead of opening an issue.

## Licence

Copyright © 2026 CuentaTe.

Formea is free software under the
[GNU Affero General Public License v3.0 or later](LICENSE). Bundled fonts and
icons keep their own licences, found next to their files in
`packages/board_view/assets/fonts/LICENSES`, `app/web/fallback-fonts` and
`packages/board_packs/assets/packs`. See [NOTICE](NOTICE).
