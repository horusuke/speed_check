import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

// Firebase Hosting はルート (/)。GitHub Pages は CI で VITE_BASE_PATH=/-/ を渡す。
export default defineConfig({
  plugins: [react()],
  base: process.env.VITE_BASE_PATH ?? '/',
})
