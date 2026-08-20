import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

// https://vite.dev/config/
// GitHub Pages (project site): https://<user>.github.io/<repo>/
export default defineConfig({
  plugins: [react()],
  base: '/-/',
})
