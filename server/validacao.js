// Validações do servidor. As mesmas regras também estão no banco (CHECK do schema.sql),
// mas validando aqui o usuário recebe uma mensagem clara (400) em vez de um erro 500.
const FORMATO_EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const FORMATO_DATA = /^\d{4}-\d{2}-\d{2}$/;
const FORMATO_TELEFONE = /^[0-9 ()+-]{8,20}$/;

export function validarDoador(dados) {
  const nome = (dados.nome || "").trim();
  if (!nome) return "Nome é obrigatório";
  if (nome.length < 2) return "Nome deve ter pelo menos 2 caracteres";
  if (nome.length > 150) return "Nome pode ter no máximo 150 caracteres";
  if (dados.email && !FORMATO_EMAIL.test(dados.email)) return "E-mail inválido";
  if (dados.email && dados.email.length > 100) return "E-mail pode ter no máximo 100 caracteres";
  if (dados.telefone && !FORMATO_TELEFONE.test(dados.telefone)) {
    return "Telefone inválido (use só números, espaços, parênteses e traço)";
  }
  if (!dados.email && !dados.telefone) return "Informe pelo menos um contato: e-mail ou telefone";
  return null;
}

export function validarDoacao(dados) {
  if (!Number.isInteger(dados.id_doador)) return "Doador é obrigatório";
  if (!FORMATO_DATA.test(dados.data_doacao || "")) return "Data inválida (use AAAA-MM-DD)";
  if (dados.data_doacao < "2020-01-01") return "A data da doação deve ser a partir de 2020";
  if (dados.observacao && dados.observacao.length > 255) {
    return "Observação pode ter no máximo 255 caracteres";
  }
  if (!Array.isArray(dados.itens) || dados.itens.length === 0) {
    return "Informe pelo menos um item";
  }
  for (const item of dados.itens) {
    if (!Number.isInteger(item.id_item)) return "Item inválido";
    if (!Number.isInteger(item.quantidade) || item.quantidade <= 0 || item.quantidade > 10000) {
      return "Quantidade deve ser um número inteiro entre 1 e 10000";
    }
  }
  return null;
}

export function validarLogin(dados) {
  if (!dados.email || !dados.senha) return "Informe e-mail e senha";
  return null;
}
