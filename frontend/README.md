# Haikus — Frontend

React + TypeScript + Tailwind CSS + Redux Toolkit, built with Vite.

## Setup

```bash
cp .env.example .env
npm install
npm run dev
```

The dev server starts on `http://localhost:3000` and proxies `/api` requests to `http://localhost:8000`.

## Scripts

| Command            | Description                    |
| ------------------ | ------------------------------ |
| `npm run dev`      | Start dev server               |
| `npm run build`    | Production build               |
| `npm run preview`  | Preview production build       |
| `npm run lint`     | Run ESLint                     |
| `npm run lint:fix` | Auto-fix lint issues           |
| `npm run format`   | Format with Prettier           |
| `npm run type-check` | TypeScript type checking     |

## Project Structure

```
src/
  components/   Reusable UI components
  pages/        Route-level page components
  services/     Axios API client and service layer
  store/        Redux store and slices
  hooks/        Typed Redux hooks
  types/        TypeScript interfaces
  utils/        Utility functions
```
