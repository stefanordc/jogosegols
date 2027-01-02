# Jogos e Gols

Aplicação web estática (HTML, CSS, JavaScript) conectada ao projeto Supabase. O banco já foi estruturado e não usa dados de demonstração.

## Executar localmente

1. Extraia o ZIP.
2. Abra o terminal na pasta que contém `index.html`.
3. Execute `python3 server.py` (ou `python server.py` no Windows) para suportar recarregamento (F5) em todas as URLs de página/aba (ex.: `/cadastros/jogadores`).
4. Abra http://localhost:8081 no navegador.
5. No painel do Supabase, habilite Anonymous Sign-Ins em Authentication (uma única vez). O aplicativo inicia uma sessão automática, sem e-mail ou senha.

É necessária conexão com a internet para carregar o SDK e acessar o Supabase. Não há instalação de dependências locais. Para hospedagem estática, publique os três arquivos `index.html`, `style.css` e `app.js`.

## Regras

- Taxa de ocupação: ao mudar a capacidade de um estádio, o app pergunta se deve atualizar os jogos já cadastrados (também há o botão Atualizar jogos em Cadastros > Estádios). Na lista de jogos, o botão ✎ define uma taxa manual ou volta ao cálculo automático. Requer `migration_ocupacao_dinamica.sql`.

- Jogos Realizados, Jogos Futuros, Jogos Adiados e Formatos/Fases de Campeonatos: requer `migration_jogos_futuros_fases.sql` executado no SQL Editor do Supabase. Em Jogos Realizados, a última rodada com escalação informada é filtrada automaticamente com botões de rodada anterior/próxima. Em Jogos Futuros, cole partidas no formato `Rodada    Casa    Fora`, vincule clubes não reconhecidos e evite confrontos duplicados na mesma temporada (permitido apenas em campeonatos marcados como Misto). Marcar `Adiado` move o jogo para Jogos Adiados até que a escalação seja informada.

- No cadastro de partidas, os botões Fixar ao lado de Data, Campeonato e Rodada mantêm os valores bloqueados para os próximos jogos. Clique em Fixado · soltar para liberar o campo. As preferências são guardadas no navegador por sessão de usuário e não interferem na edição de partidas existentes.

- A sessão anônima é mantida pelo navegador e cada sessão de usuário acessa apenas os próprios registros (RLS). Use o mesmo navegador, perfil e endereço localhost:8081; limpar os dados do site ou trocar de navegador pode impedir o acesso aos registros anteriores. A chave pública está no frontend; nenhuma chave administrativa é usada.
- Imagens são coladas pelo clipboard e redimensionadas para até 720 px; ficam no banco como data URL. Não há upload de arquivos.
- A capacidade é armazenada por partida, preservando o histórico; o banco calcula o vencedor e a ocupação.
- Público por clube considera apenas mandantes. Evolução por mês; por campeonato, evolução por rodada. Sem filtro de campeonato, rodadas com mesmo rótulo são agrupadas entre campeonatos. Use o filtro de ano para separar períodos.
- Média de ocupação é a média aritmética das taxas individuais. Aproveitamento = pontos / (3 × jogos) × 100. Vitória = 3, empate = 1, derrota = 0. Não são aplicadas punições ou regras especiais de campeonatos.
- Os dados permanecem armazenados no Supabase. Atualizações dos arquivos não alteram os registros.

## Validação

Sintaxe JavaScript verificada via Node. Banco criado e consultado via Supabase MCP; teste de ponta a ponta no navegador com sessão anônima ainda não realizado.

- A lista de jogos exibe 50 partidas por página, respeita os filtros e mantém o formulário ao navegar entre páginas. As análises continuam usando todos os jogos.

- Listas pesquisáveis: primeira opção correspondente destacada; Enter ou Tab confirma a opção após digitação. Campeonatos e clubes aparecem sem o país no rótulo. No registro de partidas, os clubes são filtrados pelo país do campeonato e não podem se repetir como mandante e visitante.

- Todos os valores de público, incluindo médias e tooltips dos gráficos, são exibidos arredondados a inteiros. O cálculo interno permanece preciso; taxas de ocupação mantêm duas casas decimais.

- O campo Público no registro e na edição de partidas formata milhares automaticamente (ex.: 12.123). O banco recebe somente o número inteiro e a ocupação utiliza esse valor.

- Ao pressionar Tab no campo Fora, a seleção da lista é confirmada primeiro. Se o estádio já estiver selecionado e tiver capacidade válida, o foco segue diretamente para Público. Sem estádio selecionado, Tab segue para Estádio. Shift+Tab mantém a navegação reversa.

- Após salvar uma partida com sucesso, o foco retorna ao campo Casa do novo formulário, mantendo os campos fixados. Em caso de erro, não há redirecionamento do foco.

### Clubes por rodada
O cadastro de jogos omite mandantes e visitantes já utilizados na mesma rodada, campeonato e ano civil. Durante a edição, a partida editada é ignorada. O Supabase também valida essa regra ao gravar.

### Versão 11
A seleção por Tab confirma a opção e move o foco no mesmo evento. O estádio é preenchido se houver um único cadastro ou, se houver vários, é sugerido o estádio do último jogo do mandante disponível. A seleção manual continua possível. O identificador de versão aparece abaixo do seletor de tema.

### Versão 12
Ao confirmar Casa ou Fora com clique, Enter ou Tab, o foco avança automaticamente para Gols casa ou Público, respectivamente. Se o estádio ainda não estiver selecionado, o foco segue para Estádio. A digitação e as setas não confirmam a seleção; Shift+Tab continua voltando.

### Versão 13
Na tela de Jogos, o botão + Cadastrar ao lado de Estádio abre um diálogo com nome, país, clube, capacidade e foto por Ctrl+V. Clube mandante e país são sugeridos. O estádio é salvo no Supabase, selecionado na partida sem recriar o formulário e o foco segue para Público. Cancelar mantém o formulário original.

### Versão 14
Ao selecionar Casa, se restar exatamente um visitante elegível na rodada, ele será preenchido automaticamente. Tab em Gols fora pula os campos já selecionados e segue para Público ou Estádio quando necessário. Os seletores de estádio exibem apenas o nome.

### Versão 58
Ao usar **Vincular existente**, **Cadastrar** ou **Mover** em um jogador não identificado, o vínculo fica salvo no Supabase (pelo ID do perfil no Transfermarkt; sem URL, por clube + camisa + nome) e é aplicado nas próximas colagens. Requer `migration_vinculos_jogadores.sql`.

### Versão 59
Vínculo automático quando há um único candidato no clube: mesma camisa e nomes compatíveis (ex.: "Aitor Paredes" e "Paredes") ou nome completo idêntico ao do perfil. O vínculo é salvo sem perguntar. Para corrigir, troque o jogador no campo da escalação e salve o jogo: o vínculo passa a apontar para o jogador escolhido.

### Versão 75
Em Jogos Realizados, a primeira coluna tem um checkbox por linha; o do cabeçalho seleciona apenas os jogos exibidos na página atual (até 50), que podem ser excluídos em massa. O checkbox ao lado de Ações, que marcava todos os jogos filtrados como adiados, foi removido. A página Danger (`/danger`) exclui todos os jogos (realizados, adiados e futuros) de um campeonato em uma temporada, após digitar EXCLUIR.

### Versão 90
No cadastro de campeonatos, foram adicionadas duas perguntas obrigatórias:
1. **Formato da temporada**: Europeu (`2026/2027`) ou Latino (`2026`).
2. **Busca de escalações**: todos os times ou somente clubes que possuírem elenco cadastrado. Quando marcado para buscar somente dos clubes com elenco cadastrado, clubes sem elenco não têm escalação buscada/exigida, clubes sem cadastro são salvos apenas com o nome encontrado, e para mandantes sem cadastro o estádio também é preenchido com o nome recebido sem buscar cadastro.

Requer `migration_campeonato_temporada_escalacoes.sql` executado no SQL Editor do Supabase.

### Versão 104
- Suporte ao formato tabular completo de colagem de jogos (23 colunas com `ID do jogo`, `Rodada`, `Data`, `Horário`, `Mandante`, placar, `Visitante`, `Estádio`, `Árbitro`, `Público`, `Equipe`, `Condição`, camisa, `Jogador`, `ID do jogador`, `Minutos jogados`, `Gols`, `Minutos dos gols`, `Assistências`, `Minutos das assistências` e cartões), mantendo compatibilidade com o formato anterior.
- Cadastro e vínculo de **Árbitros** em Cadastros → Árbitros (`/cadastros/arbitros`) e na tela/lista de jogos, com cadastro automático ao colar ou informar um árbitro ainda não cadastrado. Requer `migration_arbitros.sql` executado no SQL Editor do Supabase.

### Versão 105
- Ao colar jogos (individual ou em lote), partidas sem divergência são salvas automaticamente (com cálculo automático de posições na tabela a partir da 2ª rodada quando as rodadas anteriores estiverem completas); apenas jogos com alguma divergência (jogador não identificado, troca de camisa, gol contra ambíguo, estádio não encontrado, ocupação > 100%, posição pendente, etc.) são exibidos na tela para revisão.

### Versão 106
- Colagem em lote/tabular passa a funcionar também a partir da tela de um jogo futuro aberto, ignorando silenciosamente jogos já inseridos sem erro de divergência de clube.
- Adicionadas colunas de **Minutos jogados** (`jogo_jogadores.minutos_jogados`) e **Minuto do gol** (`jogo_gol_eventos.minuto`) no banco (`migration_minutos.sql`), no formulário de jogos, no auto-save e nas tabelas de jogadores/clubes.

### Versão 107
- Ao clicar em **Iniciar sequência de jogos**, o app exibe progresso em tempo real no botão e no status, ignora partidas já inseridas e salva cada jogo sem divergência em sequência imediata — parando apenas quando encontra uma divergência e retomando automaticamente os próximos jogos assim que ela é salva.

### Versão 108
- Suporte às novas colunas da colagem tabular: **Esquema tático** (`formacao_casa`/`formacao_fora`) e **Gols contra / Minutos dos gols contra** (somados automaticamente como gols contra a favor da equipe adversária, fechando o placar sem divergências).

### Versão 109
- Alterações somente no número da camisa de um jogador já identificado (ou com nome exato único no mesmo clube) são atualizadas automaticamente no cadastro (`jogadores.numero_camisa`, preservando a camisa dos jogos anteriores) sem interromper o salvamento automático em sequência.

### Versão 110
- **Vínculo permanente de clubes** (`migration_vinculos_clubes.sql` / tabela `clube_vinculos` + cache local): quando um nome de clube colado não for reconhecido (em jogos realizados, sequência automática ou jogos futuros), é possível vinculá-lo para sempre a um clube cadastrado; ao vincular durante a sequência, o salvamento automático é retomado imediatamente e todas as importações futuras reconhecem esse nome automaticamente.

### Versão 111
- **Numeração de camisa ignorada na identificação e validação de jogadores**: jogadores passam a ser identificados por **ID externo/vínculo**, **nome completo/popular** e **data de nascimento**, sem bloquear nem exigir confirmação por troca ou repetição de camisa.
- **Bloqueio global contra jogadores duplicados**: impede cadastrar jogadores duplicados com o mesmo **ID** ou mesmo **nome completo + data de nascimento** em qualquer clube, além de permitir buscar e mover jogadores de outros clubes diretamente pelo botão **Vincular existente**.

### Versão 112
- Removido o bloqueio e o alerta de confirmação por **capacidade/ocupação acima de 100%** tanto no salvamento automático em sequência quanto no salvamento manual de partidas.

### Versão 113
- Adicionada **tela de progressão em tempo real** (overlay de loading com barra de progresso, partida atual, contadores de salvos, confirmados no Supabase, ignorados e restantes, além do histórico ao vivo dos últimos jogos processados) durante todo o salvamento automático em sequência.

### Versão 114
- Corrigido erro `invalid input syntax for type integer: ""` ao salvar jogos com jogador sem camisa (sanitização de inteiros nulos na origem e no envio ao Supabase).
- Jogos já salvos são ignorados antes de montar a fila e não entram no total pendente do progresso.
- Clicar em qualquer partida na lista de **Jogos Realizados** abre o **pop-up de detalhes da partida** (placar com escudos, estádio, árbitro, público, ocupação, gols/assistências com minutos e escalações completas com minutos jogados e técnicos).

### Versão 115
- Sanitização de `numero_camisa` estendida também à resolução manual de jogadores pendentes (`resolveMissingEntry` e vínculo manual).
- Adicionado `_headers` (Netlify) sem cache para `index.html` e detector automático de nova versão com botão **Atualizar agora**, evitando que abas abertas continuem executando versões antigas em memória.

### Versão 116
- **Cadastro automático de estádio**: quando o estádio informado na importação em sequência, colagem individual ou formulário não existir no cadastro, ele é registrado automaticamente no Supabase (vinculado ao clube mandante, com o país do clube e capacidade inicial baseada no público da partida) e reutilizado nas partidas seguintes sem interromper o salvamento automático.

### Versão 117
- **Salvamento contínuo em segundo plano (outras abas)**: removido o travamento causado por `requestAnimationFrame` quando a aba fica em segundo plano; agora o loop usa `MessageChannel` sem throttling, guarda de `visibilitychange`, Web Lock (`navigator.locks`) para evitar congelamento da aba pelo navegador e exibe o progresso em tempo real também no título da aba.

### Versão 118
- **Importação de escalação por clube** (`migration_clube_importar_escalacao.sql` / coluna `clubes.importar_escalacao`, marcada por padrão para todos os clubes): no cadastro/edição de clubes, o checkbox **Importar escalação ao colar jogos** controla se a escalação daquele clube é preenchida automaticamente pela colagem ou se deve ser sempre preenchida manualmente, independente do campeonato. Quando desmarcado, a sequência automática pausa no jogo exibindo o aviso de escalação manual sem preencher a escalação do clube pela colagem.

### Versão 119
- **Clubes de outros países por campeonato** (`migration_campeonato_clubes_outro_pais.sql` / coluna `campeonatos.permitir_clubes_outro_pais`): no cadastro/edição de campeonatos, é possível escolher entre **Somente do país do campeonato** (padrão) ou **Permitir clubes de outro país**, liberando a seleção, busca, vínculo e colagem (Jogos Realizados e Jogos Futuros) de clubes de qualquer país — já ativado para a **MLS** (ex.: clubes do Canadá).

### Versão 120
- **Melhorias na página de Cadastros**:
  - Removido o bloco de cadastro de **Fases do campeonato por temporada** quando o tipo selecionado for **Misto** (mantido apenas para **Mata-mata**).
  - **Campeonatos**: filtros digitáveis em tempo real por **País** e **Nome do campeonato**, com paginação de **20 em 20**.
  - **Clubes**: filtros digitáveis em tempo real por **País**, **Campeonato** e **Nome do clube**, com paginação de **20 em 20**.
  - **Estádios**: filtros digitáveis em tempo real por **País**, **Clube** e **Nome do estádio**, com paginação de **20 em 20**.
  - **Jogadores**: filtros digitáveis em tempo real por **Clube**, **Nacionalidade**, **Posição** e **Nome do jogador**.

### Versão 121
- **Editar jogador cadastrado direto na resolução da escalação**: no painel de jogadores não identificados, o botão **Editar cadastrado** (e a alternância dentro de **Vincular existente**) permite pesquisar e editar um jogador já cadastrado no modal sem sair da partida, corrigindo eventuais erros do cadastro anterior e inserindo o jogador automaticamente na escalação ao salvar.
- **Disputa de pênaltis** (`migration_penaltis.sql` / `jogos.penaltis`, `gols_penalti_casa`, `gols_penalti_fora`, `vencedor_penaltis_id`): adicionado o campo **Pênaltis** (`Não` por padrão / `Sim`) após a posição do visitante; quando `Sim`, exibe **Gols Pênalti Casa** e **Gols Pênalti Fora** e define o **Vencedor nos pênaltis** de forma independente do vencedor do jogo no tempo normal.

### Versão 122
- **Substituir técnico sem vincular**: quando o registro não encontrado na escalação for um **Técnico** (ex.: auxiliar comandando o time enquanto o técnico principal cumpre suspensão), o painel oferece a opção de substituir pelo técnico do clube apenas naquela partida (**Usar [Técnico] (sem vincular)** em 1 clique quando o clube tem 1 técnico cadastrado, **Substituir sem vincular** para escolher quando há mais de um, ou **Deixar sem técnico** quando não há nenhum), sem gravar vínculo permanente.

### Versão 123
- **Ordenação nas tabelas de Jogos**: clicar em qualquer cabeçalho nas listas de **Jogos Realizados** (`Data`, `Campeonato`, `Rodada`, `Casa`, `Gols casa`, `Gols fora`, `Fora`, `Estádio`, `Árbitro`, `Público`, `Tx. ocupação`, `Vencedor`), **Jogos Futuros** e **Jogos Adiados** alterna a ordenação entre maior → menor e menor → maior.

### Versão 124
- **Clube obrigatório no cadastro (elenco continua opcional)**: nenhum campeonato salva mais partidas com clube não cadastrado silenciosamente; sempre que um clube não for reconhecido (em Jogos Realizados, sequência automática ou Jogos Futuros), o sistema pausa e obriga a vincular a um clube cadastrado ou cadastrá-lo. O elenco continua opcional nos campeonatos configurados como **Somente clubes com elenco cadastrado**.
- **Completar escalações e gols ao reenviar jogos**: ao colar novamente partidas já salvas que ainda tenham algum clube sem vínculo ou alguma escalação não registrada, o sistema atualiza a partida existente no banco vinculando o clube e registrando a escalação e os gols faltantes em vez de pular o jogo.

### Versão 125
- **Ícone de chuteira para assistências**: substituído o ícone `🅰` por um ícone vetorial de chuteira (com travas) nos detalhes da partida.

### Versão 126
- **Vínculo permanente de jogador/técnico por ID**: uma vez vinculado por ID (perfil do Transfermarkt ou ID externo da importação), o jogador/técnico é mantido e reconhecido automaticamente para sempre em qualquer partida e qualquer clube (mesmo que no cadastro atual esteja em outro clube), tanto no salvamento automático em sequência quanto na colagem e edição de partidas. Todos os jogadores/técnicos identificados com ID também passam a ter o vínculo por ID gravado automaticamente.

### Versão 127
- **Logo do site e favicon do navegador**: criada a identidade visual vetorial de **Jogos e Gols** (`logo.svg` + `favicon.png`) combinando trave com rede, bola entrando no ângulo e barras de analytics na paleta esmeralda do sistema, aplicada na barra lateral do aplicativo e no ícone da aba/favoritos do navegador.

### Versão 128
- **Filtros interdependentes em todo o site**: cada filtro agora restringe automaticamente as opções disponíveis nos demais filtros da tela com base nos registros compatíveis (por exemplo, ao selecionar **MLS** em **Jogos Realizados**, **Jogos Futuros**, **Jogos Adiados**, **Análise de público**, **Desempenho**, **Clubes** ou **Jogadores**, o campo **Clube** exibe somente clubes que disputam a MLS, e o mesmo vale para Campeonatos, Anos/Temporadas, Rodadas, Países, Nacionalidades, Posições e Cadastros).

### Versão 129
- **Cadastro de clubes por colagem em fila (clube a clube)**: em **Cadastros > Clubes**, é possível colar uma ou várias linhas no formato `Clube	País	URL do escudo` (com ou sem cabeçalho). O sistema carrega a fila com barra de progresso, pré-preenche nome, país e escudo automaticamente (com pré-carregamento dos próximos escudos), avisa se o clube já estiver cadastrado e avança automaticamente clube a clube conforme cada registro é validado e salvo (ou pulado).

### Versão 130
- **Cadastro de elencos de vários clubes de uma só vez**: em **Cadastros > Jogadores**, a colagem agora aceita a coluna **Clube** no final de cada linha (depois da foto). Cada jogador da fila seleciona automaticamente o seu clube (o nome é casado com os clubes cadastrados, ignorando acentos e prefixos como "Club"). Se o clube não existir, a fila para naquele jogador avisando qual clube falta cadastrar.
- Fotos placeholder do site de origem (`No_Photo_*.png`) são tratadas como "sem foto" e não impedem o salvamento automático.
- **Removido o aviso "Nova versão disponível"**, que reaparecia constantemente por causa de um número de versão desatualizado no código.

### Versão 131
- **Colagem de elencos ignora jogadores já cadastrados**: ao processar uma lista, quem já existe (mesmo nome completo e data de nascimento) é pulado automaticamente, sem erro, e a fila segue para o próximo. Ao final, o resumo informa quantos foram ignorados.
- **Jogador que já existe em outro clube (transferência)**: o cadastro permanece **único** (um só registro, assim gols e estatísticas somam todos os clubes). O resumo lista esses casos (ex.: `Walter Clar (Chapecoense → Atlante)`). Para usá-lo em jogos do novo clube, basta inseri-lo na escalação e usar **Mover p/ clube**, que atualiza o clube atual dele; o histórico por jogo é mantido.

### Versão 132
- **Fila de jogadores continua em segundo plano**: enquanto a fila de colagem está ativa, a página mantém um bloqueio (Web Lock) que impede o navegador de congelar a aba, um relógio em Web Worker (que não sofre throttling em aba oculta) e um vigia que retoma o item atual se o processamento travar por mais de 30 s. O bloqueio de tela (Wake Lock) é solicitado enquanto a aba está visível. Tudo é liberado quando a fila termina.
- Dica: no Chrome, em *Configurações > Desempenho*, adicione o site em "Manter estes sites sempre ativos" para que o Economizador de memória não descarte a aba.

### Versão 133
- **Vínculo de clube na colagem de elencos**: quando o nome do clube colado (ex.: "Atlético San Luis") não é reconhecido, a fila para e pede para selecionar no campo **Clube** o clube correspondente. O vínculo é aplicado aos demais jogadores do mesmo clube na fila, a fila retoma o salvamento automático e o vínculo fica guardado neste navegador para as próximas colagens.

### Versão 134
- **Correção urgente**: a versão 133 declarava `readClubAliases` duas vezes e impedia o site de abrir. O vínculo de clube da colagem agora reaproveita o sistema de vínculos já existente (salvo no Supabase, valendo também em outros computadores).

### Versão 135
- **Fila de jogadores salva sem foto**: jogador sem foto (ou com foto que não pôde ser baixada) não interrompe mais a fila; é salvo automaticamente sem imagem, desde que o restante dos dados esteja válido. A fila só para por outros problemas (clube, posição, nome em outro alfabeto, duplicidade etc.).

### Versão 136
- **Escalação manual traz a formação tática**: para clubes configurados com escalação manual (sem importação automática), a formação tática da escalação colada (ex.: 4-3-3) agora é preenchida automaticamente, tanto ao colar um jogo único quanto em lotes. O restante (titulares, reservas, técnico e gols) continua manual.
- **Editar jogador direto da escalação**: clique com o botão direito em um titular, reserva ou técnico escalado e escolha **Editar jogador** para abrir o pop-up com os mesmos campos do cadastro. Ao salvar, a escalação é atualizada.

### Versão 137
- **Correção**: a formação tática da escalação colada agora também é preenchida ao processar **vários jogos em lote** quando o clube está em escalação manual (na versão 136 só funcionava para jogo único).

### Versão 138
- **Cadastrar jogador pelo botão direito**: na escalação, clique com o botão direito em uma linha vazia (titular, reserva ou técnico) e escolha **Cadastrar jogador** para abrir o pop-up de cadastro de sempre (colar dados ou digitar); ao salvar, o jogador já entra naquela posição. Nos avisos de **jogadores não identificados**, o botão direito oferece **Cadastrar jogador** (com os dados colados já preenchidos) e **Vincular jogador já cadastrado**.

### Versão 139
- **Técnico em mais de um clube**: ao colar uma escalação, o técnico cadastrado em outro clube (ex.: Hernán Crespo no São Paulo) é reconhecido automaticamente e inserido na escalação, sem exigir "Mover p/ clube" e sem alterar o clube do cadastro. O campo Técnico também passa a listar técnicos de outros clubes (com o nome do clube ao lado). O cadastro do técnico continua único, então o histórico por jogo fica correto.

### Versão 140
- **Removidos da interface**: público, taxa de ocupação, estádio e árbitro. Saíram o menu **Análise de público**, as abas **Estádios** e **Árbitros** em Cadastros, os campos do formulário de jogo (incluindo portões fechados), as colunas e detalhes de jogos, a seção de público/estádio do clube, as métricas de público na visão geral e os avisos de "sem público". A colagem de jogos passa a ignorar essas colunas e o estádio não é mais obrigatório para salvar.
- **Dados preservados**: nada foi apagado do banco. Jogos já salvos mantêm seus valores (e a edição de um jogo antigo não os altera); novos jogos são gravados sem esses campos.

### Versão 141
- **Jogos realizados**: o filtro de rodada agora abre em **Todas** (sem seleção automática da última rodada) e o filtro de **Público** foi removido.
- **Editar rodada em massa**: selecione vários jogos e use **Editar rodada** na barra de ações para aplicar uma nova rodada a todos de uma vez. O sistema bloqueia a alteração se algum clube já tiver jogo na rodada de destino no mesmo campeonato/temporada.

### Versão 142
- **Colar lista de clubes**: clubes já cadastrados (mesmo nome e país, ou vinculados antes) são ignorados automaticamente. Quando o nome é parecido com um clube existente (ex.: "Vasco" × "Vasco da Gama"), o sistema pergunta se deve **vincular** ao existente (e ignorar) ou cadastrar como novo.

### Versão 143
- **Clube já existente no banco**: se o salvamento falhar com `clubes_nome_pais_key` (o clube existe no Supabase mas não estava na lista carregada no navegador), o sistema busca o clube no banco, carrega na lista local e, numa fila de colagem, ignora o item e segue para o próximo.

### Versão 144
- **Colagem de jogos**: removida a validação de estádio e de público na revisão antes de salvar ("Estádio não identificado automaticamente" não aparece mais). Estádio não é mais cadastrado automaticamente ao colar.

### Versão 145
- **Escalações coladas**: a identificação de jogadores e técnicos passa a usar apenas **nome exato** (popular ou completo), além de vínculos salvos por ID/URL ou por nome. Acabou o palpite por nome parecido (ex.: "Paredes" ↔ "Aitor Paredes"). Quem não for encontrado continua aparecendo como não identificado, com as opções de **vincular a um cadastro existente** ou **cadastrar na hora** (botão direito na linha).

### Versão 146
- **Clubes em jogos colados**: o clube só é identificado por **nome exato** (ou vínculo salvo). Acabou a aproximação por nome parecido (ex.: "Atlético Goianiense" → "Atlético"). Se não houver correspondência exata, o sistema pede para vincular ou cadastrar o clube.

### Versão 147
- **Vínculo errado removido**: havia um vínculo salvo "Atlético Goianiense" → "Atlético" (criado pela aproximação antiga). Ele foi apagado do banco e ignorado no navegador. Agora o jogo para pedindo para vincular ou cadastrar o clube "Atlético Goianiense".
