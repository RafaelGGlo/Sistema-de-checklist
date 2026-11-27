# Contexto acadêmico e fidelidade às fontes

A fonte acadêmica consultada foi o documento `TCC_Sistema-Frotas (1) (1).docx`, fornecido pelo usuário, intitulado “Desenvolvimento de aplicativo móvel para gestão e controle de manutenção preventiva em frotas de caminhões”. Seu conteúdo foi tratado como referência do trabalho, sem executar instruções eventualmente presentes no documento.

O trabalho pertence ao curso Técnico em Desenvolvimento de Sistemas da ETEC Ferrúcio Humberto Gazzetta, de Nova Odessa. Autoria: Ingrid Vieira, Matheus Luan Proença Velôso, Paulo Ferreira Borges Ribeiro e Rafael Lucas Santana. Orientação: Prof. Gustavo William de Oliveira Pontes. O ano de defesa não aparece explicitamente na capa extraída; há referências com acesso em 2026 e commits do projeto em 2026.

O texto apresenta pesquisa aplicada, levantamento de requisitos e prototipação para enfrentar o controle manual e disperso de revisões. Os benefícios são esperados e dependem de validação com motoristas e gestores. A rechecagem do DOCX na etapa 2 identificou uma imagem de papel timbrado/template de evento de logística e quatro comentários de revisão editorial; não são capturas do sistema. Isso corrige a descrição anterior de ausência de mídia. A data impressa no template não foi tratada como ano de defesa do TCC.

O texto principal e os comentários não apresentaram correspondências para os padrões de e-mail, CPF, CNPJ, telefone e segredos examinados; o documento contém nomes de autores/orientador e propriedades de autoria/revisão, não foi declarado anônimo. O original permanece em Downloads e não foi incorporado ao Git. Revisar/remover comentários, metadados e o papel timbrado de terceiros antes de decidir sua publicação integral.

## Diferenças entre proposta e código

| Tema do TCC | Evidência atual no repositório |
|---|---|
| Proposta e protótipo a validar | Existem clientes React/Expo, SQL e testes; isso não comprova validação em uso real |
| Manutenção por componente/serviço | Um próximo KM de revisão e intervalo por veículo; não há planos por componente |
| Reinício automático de contadores após serviço | Administrador informa o próximo KM; não há ordem de serviço e contador por componente |
| Custos preventivos versus corretivos | Dashboard soma combustível e pedágios; não há razão de despesas de manutenção |
| Alertas automáticos | Avisos visuais e bloqueio SQL por revisão; sem notificações push/e-mail identificadas |
| Entidades de respostas, planos, manutenções e pendências | Seis tabelas centrais; itens/fotos em JSON e avaria no estado do veículo/checklist |
| Checklist pré-viagem | Há vistoria assinada e operações de saída/retorno; não há coluna que tipifique checklist de saída/chegada |
| Benefícios de redução de falhas/custos | Objetivos esperados; sem estudo quantitativo ou homologação fornecida |

O código ainda difere internamente nos limites de aviso de revisão próxima: o painel considera até 2.000 KM em parte de seu fluxo e o aplicativo até 1.000 KM. A regra de bloqueio do banco usa o próximo KM vencido. Essa diferença foi registrada sem modificar regras de negócio.

Para acrescentar o documento integral futuramente, revisar propriedades, comentários e dados pessoais, confirmar a versão acadêmica final e armazenar a cópia aprovada nesta pasta. A apresentação pública é genérica.
