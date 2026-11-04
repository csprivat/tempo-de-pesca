---
atualizado: 2026-11-04
projeto: Tempo de Pesca
status: documentação consolidada
---

# Áudio integrado

## Direção

Natureza em primeiro plano, música instrumental afetiva e efeitos discretos que apoiam a leitura da pesca. O jogo já possui áudio integrado; notas antigas que descrevem apenas barramentos preparados foram superadas.

## Conteúdo encontrado e registrado

| Uso | Conteúdo |
|---|---|
| Tela inicial e créditos finais | Growing Up — Scott Buckley |
| Encerramento de Pituaçu | Childhood — Scott Buckley, escolhida em 03/11/2026 |
| Interface | Menu Selection Click — NenadSimic |
| Dique | Natureza intermitente e água ligada ao movimento do barco |
| Itacimirim | Calm ocean waves — SamsterBirdies; passos de areia |
| Pituaçu | Água de RandomMind + vento de jordir; passos de grama |
| Arremesso | Movimento da vara, molinete quando compatível e entrada da isca |
| Mordida | Aviso comum e variante para espécime troféu |
| Recolhimento | Molinete nos atos II/III; ausente no barco do ato I |
| Captura | Win sound effect — Listener, após confirmação |
| Perda | Error — EZduzziteh, para fisgada perdida/fuga/ruptura |
| Salto do tucunaré | Splash integrado no ato I |

Ambientes terrestres alternam trechos sonoros e silêncio; o Dique também usa pausas entre trechos de natureza. Não há trilha de combate dinâmica comprovada nem necessidade de música contínua em cada mapa. O ambiente de Pituaçu foi escolhido como água e vento; a opção anterior de aves foi reprovada.

## Implementação e persistência

AudioManager e componentes FishingCastAudio, FishingBiteAudio, FishingRetrieveAudio, FishingLossAudio, FishingJumpAudio, GroundFootstepAudio e IntermittentAmbience. Canais Music, SFX, Water, Fish e UI. Volumes salvos; zero silencia. Sons devem seguir eventos reais e respeitar pausa/saída do contexto.

Childhood acompanha caminhada e falas do encerramento sem reiniciar entre planos; ambiente reduzido para abrir espaço à música. Growing Up é usada nos créditos finais. Não confundir as duas cenas.

## Créditos e avaliação

Fonte de atribuições e adaptações: assets/audio/CREDITS.md, incluído no pacote Windows. Há recursos CC0, CC BY e um ambiente CC BY-NC; não generalizar todos como CC0. Esta revisão transcreve os registros locais e não é nova verificação jurídica das licenças.

docs/PLANO_SOUND_DESIGN.md contém atualizações e trechos históricos contraditórios: a lista acima reflete integrações atuais e registros específicos. Aprovações auditivas anteriores estão registradas nos documentos de seleção; testes automatizados verificam disparos e estados, não qualidade percebida da mixagem. A avaliação de volume na máquina de entrega permanece necessária.
