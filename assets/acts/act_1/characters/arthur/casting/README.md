# Sprites do garoto no barco

Todos os sprites possuem 1536 x 1024 pixels, fundo transparente e o mesmo ponto de pivô visual.

## Sequência de arremesso

1. `boat_boy_idle_<direcao>.png`
2. `boat_boy_cast_aim_<direcao>.png`
3. `boat_boy_cast_release_<direcao>.png`
4. `boat_boy_cast_followthrough_<direcao>.png`
5. Retornar para `boat_boy_idle_<direcao>.png`

O lançamento da linha e do anzol deve ocorrer no quadro `cast_release`.

As versões voltadas para a esquerda são espelhamentos exatos das versões voltadas para a direita.
