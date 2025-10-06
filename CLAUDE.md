# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

FlowiseContainer is a containerization wrapper for [Flowise](https://flowiseai.com) that provides simple build and deployment scripts. The project supports both Podman (preferred) and Docker.

## Architecture

### Container Strategy
- **Podman preferred**: If `podman` command exists, use it; otherwise fall back to Docker
- **State Management**: Flowise state persists to local volume (default: `~/.config/flowise`)
- **Port Configuration**: Default port 3000 (configurable via `PORT` env var)
- **Build Strategy**: Assets are built locally with `pnpm build` before being copied into container

### Key Scripts

- **`./start`**: Main orchestration script that:
  1. Ensures Flowise repo exists in `./Flowise` subdirectory (clones if missing, pulls updates if present)
  2. Validates repo has no uncommitted/unpushed changes
  3. Builds JS/TS assets locally using `pnpm install` and `pnpm build`
  4. Builds container image if not already present
  5. Starts the container in daemon mode

- **`./scripts/utils.sh`**: Shared utility library providing:
  - Color/formatting functions for terminal output (RGB-based)
  - Helper functions: `log()`, `debug()`, `error()`, `dir_exists()`, `has_command()`
  - Container utilities: `get_manager()`, `has_flowise_image()`
  - Git utilities: `has_uncommitted_changes()`, `has_unpushed_commits()`
  - String manipulation: `trim()`, `strip_after()`, `strip_before()`, `lc()`

### Dockerfile Variants

**`Dockerfile`** (Alpine-based, default):
- Uses Node.js 20 Alpine
- Installs Chromium for Puppeteer
- Installs `pnpm` globally
- Copies pre-built Flowise source from `./Flowise`
- Runs `pnpm install` (build happens locally before copy)
- Exposes port 3000

**`Dockerfile.bookworm`** (Debian-based, with GPU support):
- Uses Node.js 20 Bookworm Slim
- Installs Vulkan libraries for GPU support (`libvulkan1`, `mesa-vulkan-drivers`)
- Includes more comprehensive font support
- Uses corepack to enable pnpm
- Runs `pnpm build` inside container

## Development Commands

### Starting the Service (Primary Command)
```bash
./start
```
This is the main command that handles everything: ensures repo is up-to-date, builds assets locally, creates container image if needed, and starts the service.

### Custom Configuration
```bash
PORT=5000 ./start
```

### Manual Container Operations

**Podman**:
```bash
# Build only
podman build --platform linux/arm64 -t flowise:latest .

# Run
podman run -d --name flowise -p 3000:3000 flowise:latest
```

**Docker**:
```bash
# Build
docker build --no-cache -t flowise:latest .

# Run
docker run -d --name flowise -p 3000:3000 flowise:latest
```

## Project Structure

```
.
├── start                # Main orchestration script (build + run)
├── Dockerfile           # Alpine-based container (default)
├── Dockerfile.bookworm  # Debian-based container with GPU support
├── scripts/
│   └── utils.sh        # Bash utility functions library
├── README.md           # User documentation
└── Flowise/            # (Created by ./start) Cloned Flowise source
```

## Important Notes

- The `./start` script clones the Flowise repo into `./Flowise/` if it doesn't exist
- Assets are built **locally** with pnpm before being copied into the container
- The script validates that the Flowise repo is clean (no uncommitted/unpushed changes)
- Platform detection is automatic via `get_manager()` function
- All scripts source `scripts/utils.sh` for common functionality and colored output
- The build script (`./build`) has been removed; functionality is now in `./start`
