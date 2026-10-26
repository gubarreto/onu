import { defineConfig } from 'vite'

export default defineConfig({
  server: {
    port: 5173,
    proxy: {
      // Tudo que começar com /api vai para a API Express
      '/api': 'http://localhost:3000',
    },
  },
})
