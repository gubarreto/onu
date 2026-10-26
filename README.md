# ONU

Projeto Integrador Extensionista II. Esqueleto do sistema da ONG, criado com Vite+ (modelo Vanilla, JavaScript) e uma API em Express.

## O que tem aqui

- **Front-end** (Vite) em `http://localhost:5173`: a página inicial consulta a API e mostra o status.
- **API** (Express) em `http://localhost:3000`, com a rota `GET /api/health`.
- O Vite repassa tudo que começa com `/api` para a API (proxy em `vite.config.ts`).

## Requisitos

- Node.js 20 ou mais novo
- pnpm (ou npm)

## Como rodar

```bash
# 1. Instalar as dependências
pnpm install

# 2. Criar o arquivo de variáveis de ambiente
cp .env.example .env      # no Windows (PowerShell): Copy-Item .env.example .env

# 3. Em um terminal, subir a API
pnpm run api

# 4. Em outro terminal, subir o front-end
pnpm run dev
```

Depois abra `http://localhost:5173`. A página deve mostrar **Status da API: ok** com a data e a hora.

Para testar só a API: `http://localhost:3000/api/health`.

## Estrutura

```
server/index.js   API Express (rota GET /api/health)
src/main.js       Página inicial que mostra o status da API
vite.config.ts    Configuração do Vite com o proxy /api
.env.example      Modelo das variáveis de ambiente (o .env não vai para o GitHub)
```
