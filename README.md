<p align="center"><img src="assets/logos/checklist-frotas.png" width="150" alt="Ícone do Checklist de Frotas"></p>

# Checklist de Frotas

Inspeção veicular e acompanhamento operacional de frotas em um painel administrativo e um aplicativo para motoristas. **TCC do curso Técnico em Desenvolvimento de Sistemas da ETEC Ferrúcio Humberto Gazzetta.**

![React 19](https://img.shields.io/badge/React-19-149eca) ![React Native](https://img.shields.io/badge/React_Native-0.86-149eca) ![Expo SDK 57](https://img.shields.io/badge/Expo-SDK_57-000020) ![Supabase](https://img.shields.io/badge/Supabase-PostgreSQL-3ecf8e)

[Sobre](#sobre) · [Funcionalidades](#funcionalidades) · [Demonstração](#demonstração) · [Tecnologias](#tecnologias) · [Arquitetura](#arquitetura) · [Execução local](#execução-local) · [Banco de dados](#banco-de-dados) · [Equipe](#equipe) · [Documentação](#documentação)

Projeto acadêmico em evolução. A auditoria passou de 29 para **4 apontamentos**, sem críticos; o painel está com zero. Há ressalvas nas ferramentas móveis e validação em aparelho. A [publicação e validação](docs/PUBLICATION.md) registra os limites desta versão. APK, release e OTA exigem execução manual confirmada; commits de documentação não distribuem o aplicativo.

## Sobre

O controle de revisões e avarias em cadernos ou planilhas dispersas dificulta recuperar históricos e planejar a manutenção. O projeto busca centralizar informações de caminhões, padronizar vistorias e apoiar a prevenção por quilometragem.

Motoristas registram inspeções, fotos, assinatura, viagens e despesas. Gestores acompanham disponibilidade, registros operacionais e acessos. O público-alvo são motoristas e gestores de transportadoras que precisam organizar o controle da frota. Melhor comunicação de falhas e planejamento são benefícios esperados; não há comprovação quantitativa de redução de custos ou acidentes fornecida neste repositório.

## Funcionalidades

“Implementada” identifica fluxo existente no código; não equivale a homologação em produção.

| Recurso | Situação | Escopo atual |
|---|---|---|
| Inspeção veicular | Implementada | 16 avaliações, observações, KM e próxima revisão |
| Fotografias | Implementada | Seis posições obrigatórias, câmera/galeria, compressão e ampliação no painel |
| Assinatura e PDF | Implementada | Assinatura desenhada, relatório com fotos e compartilhamento; sem certificado digital |
| Checklist de saída e chegada | Parcial | Vistoria e viagens com saída/retorno; sem formulários persistidos de tipos distintos |
| Veículos | Implementada | Cadastro, foto, situação, consulta e arquivamento |
| Motoristas e permissões | Implementada | Contas, administrador/motorista e ativação; criar/excluir exige Edge Function |
| Viagens | Implementada | Saída, destino, retorno e KM com validação SQL |
| Abastecimentos e pedágios | Implementada | Lançamentos pelo motorista/painel, vinculados à operação |
| Pátio e saídas | Implementada | Disponibilidade e situação dos veículos |
| Manutenção preventiva | Parcial | Alertas, bloqueio por revisão vencida e próximo KM; sem plano por componente ou ordens de serviço |
| Indicadores | Implementada | Disponibilidade, viagens, KM, combustível/pedágios por período e CSV de viagens |
| Custos de oficina e notificações externas | Planejada | Sem razão de custos de manutenção, push/e-mail ou agendador identificado |

O TCC apresenta proposta e resultados esperados. As [diferenças entre documento e implementação](docs/academic/README.md) estão registradas explicitamente.

## Demonstração

Capturas da interface real com dados de teste, sem operação real de transportadora. As telas móveis são da versão web responsiva. O ícone no topo já existia no projeto e não representa uma tela do sistema.

![Dashboard administrativo](docs/screenshots/dashboard.png)

![Pátio e gerenciamento de veículos](docs/screenshots/patio.png)

![Registro de revisão preventiva](docs/screenshots/revisao.png)

<p><img src="docs/screenshots/motorista-login.png" width="260" alt="Acesso do motorista"><img src="docs/screenshots/motorista-checklist.png" width="260" alt="Checklist com dados de teste"></p>

[Origem das capturas e roteiro de vídeo](docs/screenshots/README.md). O vídeo demonstrativo ainda está pendente.

## Tecnologias

| Categoria | Tecnologias utilizadas |
|---|---|
| Painel web | React 19, React DOM e Vite 8.2; React Router nas páginas locais de modelo |
| Aplicativo | Expo SDK 57, React Native 0.86.3, React Navigation, React Native Web e AsyncStorage |
| Recursos móveis | Expo Camera/Image Picker/Image Manipulator, Signature Canvas/WebView, Print/Sharing/File System e pdf-lib |
| Serviços | Supabase JS 2, Data API, RPC SQL e Realtime; Edge Function em TypeScript/Deno |
| Banco e autenticação | PostgreSQL, Supabase Auth e RLS |
| Armazenamento | Fotos/assinaturas como data URLs no PostgreSQL e rascunho local; bucket privado definido em SQL |
| Desenvolvimento | JavaScript/JSX, TypeScript auxiliar, npm/lockfiles, Node Test Runner, Oxlint, ESLint, Git e GitHub Actions |
| Distribuição | Expo Updates/EAS e iniciadores Windows em C#/.NET Framework/PowerShell |

O código Firebase antigo e o template inativo foram preservados em backup privado. Não integram a entrada ativa React Navigation.

## Arquitetura

```mermaid
flowchart LR
  A[Administrador no painel React] --> AUTH[Supabase Auth]
  M[Motorista no Expo] --> AUTH
  A --> API[Data API e RPC SQL]
  M --> API
  API --> DB[(PostgreSQL com RLS)]
  DB --> RT[Realtime e consultas periódicas]
  RT --> A
  RT --> M
  A --> EDGE[Edge Function gerenciar-usuarios]
  EDGE --> ADM[Auth Admin no servidor]
  M --> PDF[PDF e compartilhamento local]
```

Os clientes compartilham serviços, sem conexão direta entre si. A chave publicável fica no cliente; credenciais administrativas ficam no servidor. Fotos/assinaturas são gravadas com o checklist, sem upload ativo para o bucket Storage. [Arquitetura e controle de acesso](docs/ARCHITECTURE.md).

## Execução local

Os workflows usam Node 24; os testes locais foram executados com Node 26.5.0/npm 11.17.0 no Windows. Android nativo exige toolchain própria e iOS exige macOS.

```powershell
git clone https://github.com/RafaelGGlo/Sistema-de-checklist.git
cd Sistema-de-checklist
Copy-Item dashboard-frota/.env.example dashboard-frota/.env.local
Copy-Item frota-app/.env.example frota-app/.env.local
npm --prefix dashboard-frota ci
npm --prefix frota-app ci
```

Preencha URL e chave **publicável de um Supabase de desenvolvimento**. Preserve ambientes locais já existentes. Inicialize a base e ative sua conta conforme [INSTALLATION.md](docs/INSTALLATION.md). Nunca use service_role no cliente.

Em terminais separados:

```powershell
cd dashboard-frota
npm run dev:3210
```

```powershell
cd frota-app
npm run web
```

Painel em http://127.0.0.1:3210; o Expo informa a porta web, normalmente 8081. Para cliente nativo compatível use npm start. Consulte [APK local](frota-app/APK-LOCAL.md); a exportação Android/Hermes não substitui uma build de APK homologada.

```powershell
# Na raiz, sem acessar o banco online
node --test dashboard-frota/tests/*.test.mjs frota-app/tests/*.test.mjs supabase/functions/gerenciar-usuarios/handler.test.mjs scripts/tests/*.test.mjs
npm --prefix dashboard-frota run build
npm --prefix dashboard-frota run lint
npm --prefix frota-app run lint
node scripts/gerar-sql.mjs --check
node scripts/validar-documentacao.mjs
```

O lint móvel tem quatro avisos documentados. Exportações Expo, testes SQL/Playwright e limites da validação estão em [INSTALLATION.md](docs/INSTALLATION.md).

## Banco de dados

Seis tabelas centrais: usuarios, veiculos, viagens, checklists, abastecimentos e pedagios. RLS restringe dados por perfil; RPCs/triggers validam operações e revisão por KM.

Para Supabase **novo e vazio**, execute uma vez [novo_supabase_completo.sql](database/novo_supabase_completo.sql). Alternativa legada validada: 002 → 003 → 004. Escolha uma entrada e não execute cargas de apresentação em produção. [Modelo, diagrama ER, funções e políticas](docs/DATABASE.md).

## Equipe

**Instituição:** Escola Técnica Estadual de Nova Odessa — ETEC Ferrúcio Humberto Gazzetta.<br>
**Curso:** Técnico em Desenvolvimento de Sistemas.<br>
**Orientador:** Prof. Gustavo William de Oliveira Pontes.

- Ingrid Vieira
- Matheus Luan Proença Velôso
- Paulo Ferreira Borges Ribeiro
- Rafael Lucas Santana

O desenvolvimento registrado no repositório é de **2026**. O ano de defesa não está explícito na capa fornecida e permanece a confirmar. Não foram atribuídas responsabilidades individuais sem fonte.

## Documentação

- [Publicação e validação](docs/PUBLICATION.md)
- [Instalação e testes](docs/INSTALLATION.md)
- [Arquitetura](docs/ARCHITECTURE.md)
- [Banco de dados](docs/DATABASE.md)
- [Contexto acadêmico](docs/academic/README.md)
- [Segurança e análise das dependências](docs/DEPENDENCY_SECURITY.md)
- [Revisão de compatibilidade](docs/COMPATIBILITY_REVIEW.md)
- [Distribuição manual](frota-app/ATUALIZACOES.md)
- [Iniciadores Windows](INICIAR.md)

Nenhuma licença global foi adicionada. O [aviso MIT da Expo](frota-app/LICENSE) foi preservado e não foi adotado como licença geral do TCC. A decisão de licença e o uso público da identidade Checklist de Frotas permanecem com os autores/responsável.
A versão pública usa apresentação genérica e histórico independente.
