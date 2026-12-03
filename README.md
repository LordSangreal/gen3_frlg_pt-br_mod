# [PT-BR] Versão Brasileira (FireRed / LeafGreen)

Tradução para português do Brasil dos **diálogos** de *Pokémon FireRed* e *Pokémon LeafGreen* no formato de **mod para o gen1recomp**.

Ao longo dos anos, tem existido várias fã-traduções do Pokémon FireRed/LeafGreen, lançadas entre 2010 e 2014. Mas elas ora possuíam diversos erros, ou eram incompletas, ou faziam o jogo travar em momentos específicos. Isso até abril de 2026, quando um romhacker chamado Breno [lançou sua própria tradução](https://www.romhacking.net.br/index.php?topic=3337.0). É a mais completa de todas, com todos os textos traduzidos, todos os gráficos editados, e fazendo uso das terminologias mais atuais que são usadas tanto em Pokémon Go / TGC Pocket / TGC Lite como nas traduções lançadas pelo grupo [Elite dos Quatro Traduções](https://e4t.com.br/).

Eu tenho ajudado o Breno revisando a tradução mais cedo esse ano. E após as revisões, portamos a tradução dele primeiramente para o [PokéMMO](https://pokemmo.com/), permitindo jogar a região de Kanto totalmente em português. Em meados de outubro, com a permissão do Breno e fazendo uso do processo de porte pro PokéMMO em parte, LordSangreal e Solid One se juntaram para portar a tradução dessa vez para o [gen1recomp](https://github.com/bryanthaboi/gen1recomp), na forma de uma mod instalável, assim resultando nesse repositório.

Foi um processo bastante trabalhoso, e que fez uso considerável de tokens de IA para automatizar o processo de porte de textos dos arquivos XML e ASM para o formato LUA do gen1recomp. Ao longo das semanas, a mod foi sendo refinada, recebendo mais revisões textuais dos usuários, seguido de edições gráficas como a tela-título, as telas de batalha e as telas de sumário. Ela está próxima de ser completada, exceto por alguns diálogos ainda não cobertos, e alguns bugs anotados no [TODO.md](TODO.md).

A mod foi testada por mim tanto no PC como no meu celular, e também tanto com o jogo avulso como combinando com algumas mods. Ela funcionou muito bem em conjunto com as seguintes mods:

- [Voxel Diorama](https://github.com/Tooandorisu/Voxel-Diorama): Adiciona cenários 3D com voxels. Tem visual agradável e é mais leve do que as outras contrapartes da gen1 e gen2, embora possua alguns bugs aqui e ali. Também implementa ciclos de dia e noite.
- [Kanto Gear](https://github.com/AverageConsumer/kanto-gear): Adiciona uma tela touch inferior, com diversos widgets complementares ao jogo. Excelente para jogadores de portáteis com duas telas, ou jogadores querendo jogar o jogo com o celular na vertical. Ela inclusive conta com uma tradução PT-BR que ajudei a fazer, junto aos criadores.
- [Cross-Game Music](https://github.com/Tooandorisu/Cross-Game-Music): Permite trocar as músicas originais do jogo pelas do Pokémon Red/Blue/Yellow (permitindo uma experiência próxima ao do GB Sounds), e também de outros jogos como Pokémon Gold/Silver/Crystal (fazendo uso das músicas remixadas de Kanto, existentes nesse jogo).
- [Nuzlocke](https://github.com/Deluxe0111/nuzlocke): Permite gerar partidas customizadas configuráveis, com regras tipo: morte permanente, aleatorizador de pokémon e itens em regiões, etc. Usei mais pelo aleatorizador, e funcionou muito bem.
- [BW Animated Sprites](https://github.com/DarkHeros09/BW-Animated-Sprites): Troca os sprites originais estáticos dos Pokémon pelos sprites animados do Pokémon Black/White.
- [Gen1Arena](https://github.com/wild1walker/Gen1Arena): Troca os fundos de batalha padrões por imagens 2D, variando de acordo com o local que o jogador se encontra. Inclui um conjunto padrão de backgrounds feitos pela comunidade, aparentemente feitos com IA.

E é isso. Espero que usufruam do gen1recomp com essa tradução, tal qual também usufruímos no processo.

## Créditos

- **Breno**: Tradução original de FRLG para GBA, lançada em abril 2026;
- **LordSangreal**: Criação do mod, port inicial dos textos, e revisão;
- **Solid One**: Tradução, revisão, gráficos e teste;
- **Miro**: Revisão e teste;

## Trabalho Humano vs Inteligência Artificial

Decidi adicionar esse aviso nos meus projetos para fins de transpar~encia, quanto a quais áreas dele teve envolvimento de IA e quais não tiveram.

Na parte criativa, todos os textos traduzidos, gráficos editados, revisão textual e testes ingame foram todos feitos manualmente pelo Breno.

Na parte das ferramentas, o grosso do trabalho de porte de scripts, consistindo num gigantesco trabalho de ctrl+c e ctrl+v de linhas, foi fortemente automatizado por IA num processo que gastou vários tokens de IA tanto meus como do LordSangreal. Utilizei bastante GitHub Copilot dentro do VSCode, onde nele configurei um workspace contendo os arquivos traduzidos XML e ASM numa pasta, os arquivos de uma mod de tradução em outra, e um AGENTS.md contendo todas as instruções de qual é o objetivo final a ser atingido. Isso permitiu fazer em semanas o que normalmente levariam meses.

Dito isso, estimo que cerca de metade do projeto consiste de trabalho humano, e o restante de inteligência artificial, usado largamente para fins de automação e desenvolvimento assistido por IA.

## Instalação

1. Assegure-se de ter importado as roms do Pokémon FireRed e/ou LeafGreen.
2. Vá na seção releases do repositório, baixe o arquivo .zip da versão mais recente, e instale no gen1recomp através de sua interface.
3. Execute o jogo e verifique se o mesmo passa a ficar em português.