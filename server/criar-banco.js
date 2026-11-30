// Cria o banco do zero rodando database/schema.sql e depois database/seed.sql.
// Alternativa ao SOURCE no cliente do MySQL. Uso: pnpm run db
import "dotenv/config";
import { readFile } from "node:fs/promises";
import mysql from "mysql2/promise";

const conexao = await mysql.createConnection({
  host: process.env.DB_HOST,
  port: Number(process.env.DB_PORT) || 3306,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  multipleStatements: true,
});

try {
  for (const arquivo of ["database/schema.sql", "database/seed.sql"]) {
    await conexao.query(await readFile(arquivo, "utf8"));
    console.log(`${arquivo}: ok`);
  }
} catch (erro) {
  console.error("Erro ao criar o banco:", erro.message);
  process.exitCode = 1;
} finally {
  await conexao.end();
}
