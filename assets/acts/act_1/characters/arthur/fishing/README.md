# Sprites de espera e fisgada

Todos os sprites possuem 1536 x 1024 pixels, transparência real e o mesmo pivô visual.

## WAIT

- Exibir `boat_boy_wait_<direcao>.png` enquanto o anzol aguarda uma mordida.

## HOOK

1. `boat_boy_hook_bite_<direcao>.png`
2. `boat_boy_hook_react_<direcao>.png`
3. Manter o último quadro até a mudança da fase.

A animação é somente visual. O sucesso da fisgada continua dependente da entrada do jogador e da janela de tempo já implementada.

As versões esquerdas são espelhamentos exatos das versões direitas.
