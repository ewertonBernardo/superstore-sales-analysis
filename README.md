# 📊 Análise de Vendas e Rentabilidade — Superstore Sales

> **Status do Projeto:** 🚧 Em desenvolvimento (Etapa de Pré-processamento e Transformação SQL)

## Objetivo
Analisar os dados históricos de vendas da *Superstore* para identificar padrões de faturamento, rentabilidade, impacto de descontos e desempenho por região e categoria de produtos.

## Tecnologias Utilizadas
* **Banco de Dados & Pré-processamento:** PostgreSQL (SQL)
* **Visualização de Dados:** Power BI
* **Versionamento:** Git & GitHub

## Estrutura do Repositório
* `sql/` — Scripts de exploração, qualidade de dados (*Data Quality*) e criação da `View` tratada.
* `powerbi/` — Arquivo do dashboard interativo (`.pbix`).
* `docs/` — Imagens e recursos visuais da documentação.
* `data/` — Dataset usado no projeto.

## Roadmap do Projeto
- [x] Ingestão dos dados brutos no PostgreSQL
- [x] Diagnóstico inicial de qualidade (nulos e duplicidades)
- [ ] Limpeza, tipagem e criação de novas métricas (*Feature Engineering*) no SQL
- [ ] Criação da `View` final para consumo
- [ ] Modelagem e construção do dashboard no Power BI
- [ ] Documentação final de insights
