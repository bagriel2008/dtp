## Projeto de esqueleto para ser usado no desafio final do DTP 2026 - Trilha de Engenharia de Dados

### Configuração basica:
1. Criar um projeto dentro da GCP ou utilizar um existente
2. Criar uma conta de serviço/service account, com permissão de edição no projeto
3. Gerar chaves da conta de serviço e fazer download como JSON
4. Inserir o JSON da conta de serviço na pasta keys/ na raiz do projeto
5. Utilizar essa conta de serviço nos scripts Python para conexão com a GCP
6. Utilizar essa conta de serviço para conectar o dbt ao BigQuery, ajustando o caminho dela dentro de dbt/profiles.yml