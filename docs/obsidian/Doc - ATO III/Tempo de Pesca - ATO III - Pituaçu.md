---
atualizado: 2026-11-04
projeto: Tempo de Pesca
status: documentação consolidada
---

# ATO III — Pituaçu

## Conteúdo atual

Mapa pituacu, ato act_3, personagem com player_age local 12. Cena scenes/Pituacu.tscn. Lagoa/parque com identidade espacial própria, caminhada, câmera de navegação e pesca, parallax, vegetação, rochas, partículas, pedalinhos e peixes ornamentais. Arthur e Cristian têm apresentação integrada.

## Pesca e progressão

População capturável: tainha, tucunaré e traíra. O tucunaré reutiliza o recurso aprovado do ato I. Traíra e tainha são representações por nome popular, sem afirmação taxonômica específica.

ShoreFishingEncounter reutiliza o núcleo terrestre, com dados em assets/data/pituacu_fish_encounters.json. O troféu narrativo é a traíra. A cena atual configura story_prerequisite_species como lista vazia: não exigir capturar tainha e tucunaré como condição narrativa adicional. O acesso ao mapa depende de concluir o ato II.

Após a captura narrativa, GameState registra act_3 concluído e pending_pituacu_celebration. A celebração suspende a interação de pesca e apresenta Arthur/Cristian. A pendência permite retomar a apresentação sem duplicar a captura.

## Cristian

NPC com ciclo autônomo de espera, arremesso, pesca e recuperação. Enrosco é um evento de apresentação, não uma segunda simulação de captura. Pausa, menus e situações críticas respeitam sua elegibilidade. Documentos registram revisões de contato da vara nas mãos e identidade visual; isso não certifica todas as poses em qualquer resolução.

## Encerramento atual

As caixas de fala do encerramento usam fundo creme, contorno escuro e cantos de 6 px. A cauda aponta para quem fala.

Comemoração → PituacuCutscene → FinalCredits → menu principal. A cutscene combina caminhada, mídia e três falas sobre crescimento e próximas pescarias. Música Childhood, de Scott Buckley, contínua entre planos e falas, com ambiente de água/vento reduzido.

Durante a caminhada final, clicar no envelope “Não abra” abre a janela “Para você, meu filho” e inicia a mensagem em vídeo. A caminhada e o áudio da cutscene ficam pausados. O botão “Voltar à caminhada”, a ação de cancelar ou o fim do vídeo retomam a caminhada do mesmo ponto. Se o jogador abrir o envelope novamente, a mensagem começa do início.

Créditos finais: Growing Up, fotos reais, vídeo memoria.ogv, autoria/ferramentas, agradecimento a Ricardo Andrade e créditos de terceiros. Há opção de pular. O fim retorna ao menu; a cena isolada dos créditos também possui retorno de segurança ao menu.

## Verificação e pendências

RunAct3 passou em execução principal, retomada e conclusão em 04/11/2026; exercita espécies de Pituaçu, quatro ciclos de Itacimirim e verificações do Dique. Existem registros de PITUACU_CUTSCENE_OK e FINAL_CREDITS_PROBE_OK. Não equivalem a assistir integralmente ao final no computador da entrega.

Não há mapa IV em MapRegistry. Menções antigas a próxima fase são legado textual, não conteúdo implementado. Diálogo/créditos ainda contêm texto direto em português. Galeria de replay e dedicatória adicional permanecem sugestões.

Fontes: docs/ATO_III_DESENVOLVIMENTO.md, PLANO_ATO_III_PITUACU.md, scripts/PituacuEnvironment.gd, PituacuCutscene.gd, FinalCredits.gd e scenes/Pituacu.tscn.
