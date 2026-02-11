# Modern WordPress Boilerplate V3

A modern WordPress development environment powered by Vite, DDEV, Tailwind CSS v4, and Alpine.js.

## Quick Start

```bash
git clone <repo-url> my-project
cd my-project
bash scripts/setup/setup-project.sh
```

This single command will:

1. Check for and install missing dependencies (Docker, DDEV, Node.js)
2. Start the DDEV environment (PHP, MariaDB, Nginx)
3. Download WordPress core
4. Install Composer and npm dependencies
5. Build frontend assets

Then follow the instructions printed at the end — open the site URL, complete the WordPress install wizard, and activate the theme.

To start developing:

```bash
npm run watch
```

## Requirements

These must be on your host machine. The setup script will check for them and help install any that are missing.

| Tool | Purpose | Install |
|---|---|---|
| Docker | Container runtime | [Docker Desktop](https://www.docker.com/products/docker-desktop/), [OrbStack](https://orbstack.dev/), or [Colima](https://github.com/abiosoft/colima) |
| DDEV | Local WordPress environment | `brew install ddev/ddev/ddev` |
| Node.js | Vite build tool (runs on host) | Via [nvm](https://github.com/nvm-sh/nvm) — version pinned in `.nvmrc` |

PHP, Composer, MariaDB, and Nginx all run inside the DDEV container — you don't need them on your machine.

## npm Scripts

| Command | Description |
|---|---|
| `npm run setup` | Bootstrap the project (prereqs + DDEV + install + build) |
| `npm run watch` | Start Vite HMR + block watcher + linting |
| `npm run dev` | Vite dev server only |
| `npm run build` | Production build (theme + blocks) |
| `npm run lint` | Biome linting (JS/TS/CSS) |
| `npm run lint:php` | PHPStan static analysis |
| `npm run format` | Prettier formatting (all files + Tailwind class sorting) |
| `npm run typecheck` | TypeScript type checking |
| `npm run test` | Vitest unit tests |
| `npm run test:php` | Pest PHP tests |
| `npm run test:e2e` | Playwright end-to-end tests |

## Tech Stack

| Concern | Tool |
|---|---|
| Build | Vite |
| CSS | Tailwind CSS v4 (Lightning CSS built-in) |
| Frontend JS | Alpine.js |
| Complex widgets | React islands |
| Block editor | React (required by Gutenberg) |
| Templating | BladeOne (standalone Blade) |
| Local dev | DDEV (Nginx + PHP-FPM + MariaDB) |
| PHP linting | PHPStan |
| JS/TS linting | Biome |
| Formatting | Prettier (all languages + Tailwind class sorting) |
| PHP testing | Pest |
| JS testing | Vitest |
| E2E testing | Playwright |

## Project Structure

```
├── .ddev/                  # DDEV configuration
├── .github/                # CI/CD workflows
├── infrastructure/         # Terraform, Nginx, deploy scripts
├── scripts/                # Setup and automation scripts
├── src/
│   ├── blocks/             # Gutenberg block source
│   ├── components/         # Shared React components (block editor)
│   ├── css/                # Tailwind entry files
│   ├── js/                 # Alpine.js + React islands
│   ├── types/              # Shared TypeScript types
│   └── utils/              # Shared utilities
├── vite/                   # Custom Vite plugins (WP externals, .asset.php, blocks)
├── web/                    # WordPress document root
│   └── wp-content/
│       └── themes/
│           └── base-theme/ # Theme (PHP, Blade views, built assets)
├── e2e/                    # Playwright E2E tests
└── tests/                  # Pest PHP tests
```

## CSS Convention

- **Frontend**: standard Tailwind classes — `bg-primary`, `text-lg`
- **Block editor**: `tw:` prefix — `tw:bg-primary`, `tw:text-lg` (avoids WordPress admin CSS conflicts)
