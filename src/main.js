import './style.css'

const app = document.querySelector('#app')

app.innerHTML = `
  <main class="card">
    <h1>ONU</h1>
    <p class="sub">Projeto Integrador Extensionista II</p>
    <p id="status" class="status">Consultando a API...</p>
    <p id="hora" class="hora"></p>
  </main>
`

const statusEl = document.querySelector('#status')
const horaEl = document.querySelector('#hora')

async function carregarStatus() {
  try {
    const resposta = await fetch('/api/health')
    if (!resposta.ok) throw new Error(`HTTP ${resposta.status}`)
    const dados = await resposta.json()
    statusEl.textContent = `Status da API: ${dados.status}`
    statusEl.classList.add('ok')
    horaEl.textContent = `Data e hora: ${new Date(dados.hora).toLocaleString('pt-BR')}`
  } catch (erro) {
    statusEl.textContent = 'Status da API: indisponível'
    statusEl.classList.add('erro')
    horaEl.textContent = 'Confira se a API está rodando (npm run api).'
  }
}

carregarStatus()
