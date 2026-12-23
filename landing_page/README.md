# SoftPlayer landing page

The marketing site for SoftPlayer, live at
**[softplayerlandingpage.vercel.app](https://softplayerlandingpage.vercel.app)**.

It is a small single-page app built with [React 18](https://react.dev/) and
[Vite 5](https://vite.dev/), styled with plain CSS.

## What's inside

```
landing_page/
├── public/                 # Static files served as-is (logo, favicon, app screenshots)
├── src/
│   ├── components/
│   │   ├── Hero.jsx         # Headline, call to action and branding
│   │   ├── Features.jsx     # Feature highlights
│   │   ├── AppShowcase.jsx  # Interactive mock of the Now Playing screen
│   │   ├── Screenshots.jsx  # Screenshot gallery
│   │   └── Footer.jsx       # Links and credits
│   ├── App.jsx              # Page layout
│   ├── main.jsx             # React entry point
│   └── index.css / App.css  # Styles
├── index.html
└── vite.config.js
```

## Run it locally

Requires [Node.js](https://nodejs.org/) 18 or newer.

```bash
cd landing_page
npm ci          # install the exact versions from package-lock.json
npm run dev     # start the dev server with hot reload
```

## Other scripts

| Command | What it does |
| --- | --- |
| `npm run build` | Builds the production site into `dist/` |
| `npm run preview` | Serves the production build locally |
| `npm run lint` | Runs ESLint over the source |

## Deployment

The site is deployed on [Vercel](https://vercel.com/). Any static host works:
run `npm run build` and serve the `dist/` folder.

## Contributing

Changes to the landing page follow the same process as the app. See
[CONTRIBUTING.md](../CONTRIBUTING.md) in the repository root.
