// ============================================================
// sh_zero_black.fsh  (fragment shader)
// Roda UMA VEZ PARA CADA PIXEL desenhado do sprite.
// Ele lê a cor do pixel e decide: "troco por outra ou deixo igual?"
// ============================================================

// Variáveis que vêm do vertex shader (.vsh). Não mexa nelas.
varying vec2 v_vTexcoord;   // posição do pixel dentro da textura do sprite
varying vec4 v_vColour;     // cor/alpha do draw (o c_white e o alpha do draw_sprite_ext)


// ------------------------------------------------------------
// same(): pergunta "a cor 'a' é igual a (r,g,b)?"
// Os valores são de 0 a 255 (os mesmos que você vê num editor de imagem).
// Usei "< 0.5" de margem para evitar erro de arredondamento do computador.
// Retorna true se os 3 canais (vermelho, verde, azul) baterem.
// ------------------------------------------------------------
bool same(vec3 a, float r, float g, float b)
{
    return abs(a.r - r) < 0.5 && abs(a.g - g) < 0.5 && abs(a.b - b) < 0.5;
}


// ------------------------------------------------------------
// col(): converte uma cor de 0..255 para 0..1.
// A placa de vídeo trabalha com cores de 0.0 a 1.0, não de 0 a 255.
// Assim você escreve col(72, 72, 72) em vez de 0.2823...
// ------------------------------------------------------------
vec3 col(float r, float g, float b)
{
    return vec3(r, g, b) / 255.0;
}


void main()
{
    // Pega a cor original do pixel no sprite (valores de 0.0 a 1.0, mais o alpha).
    vec4 base = texture2D(gm_BaseTexture, v_vTexcoord);

    // Converte a cor para 0..255, para poder comparar com os números da tabela.
    // O "+ 0.5" e o floor() servem para arredondar corretamente.
    vec3 c = floor(base.rgb * 255.0 + 0.5);

    // "o" é a cor de saída. Começa igual à original:
    // se nenhuma regra abaixo casar, o pixel fica como estava
    // (é o que acontece com o branco F0F0F0 e a pele F0C090).
    vec3 o = base.rgb;

    // --------------------------------------------------------
    // TABELA DE TROCAS
    // Formato:  same(c, R, G, B)  ->  cor ORIGINAL (vermelho)
    //           col(R, G, B)      ->  cor NOVA (black)
    // --------------------------------------------------------
    if      (same(c,  96.0,   0.0,   0.0)) o = col( 24.0,  24.0,  24.0); // vermelho escuro -> quase preto (sombra)
    else if (same(c, 144.0,   0.0,   0.0)) o = col( 48.0,  48.0,  48.0); // vermelho médio  -> cinza escuro
    else if (same(c, 240.0,  16.0,   0.0)) o = col( 72.0,  72.0,  72.0); // vermelho forte  -> cinza (cor principal da armadura)
    else if (same(c, 232.0, 104.0, 104.0)) o = col(128.0, 128.0, 128.0); // rosa claro      -> cinza claro (brilho)
    else if (same(c, 168.0, 176.0, 200.0)) o = col(168.0, 176.0, 192.0); // metal claro (quase igual)
    else if (same(c,  64.0, 192.0, 112.0)) o = col( 40.0, 200.0, 152.0); // verde           -> verde-água
    else if (same(c,   0.0, 128.0, 248.0)) o = col( 80.0,  88.0, 192.0); // azul            -> azul arroxeado
    else if (same(c, 152.0,  88.0,  64.0)) o = col(120.0,  96.0,  80.0); // marrom          -> marrom acinzentado
    else if (same(c,  24.0, 120.0,  40.0)) o = col( 24.0, 104.0, 104.0); // verde escuro    -> azul-esverdeado escuro
    else if (same(c,  32.0,  40.0,  72.0)) o = col( 32.0,  40.0,  56.0); // contorno azulado (quase igual)
    else if (same(c,  96.0, 104.0, 128.0)) o = col( 96.0, 104.0, 120.0); // cinza azulado (quase igual)
    else if (same(c, 232.0, 200.0,  56.0)) o = col(200.0, 184.0, 152.0); // amarelo (cabelo)-> bege acinzentado
    else if (same(c, 200.0, 128.0,  96.0)) o = col(168.0, 136.0, 104.0); // pele sombreada  -> tom mais apagado
	
	// ---------------- ESPADA (arco do golpe) : verde -> roxo ----------------
    else if (same(c,  40.0, 184.0,  88.0)) o = col(112.0,  48.0, 200.0); // verde escuro (borda externa) -> roxo escuro
    else if (same(c,  56.0, 200.0, 112.0)) o = col(136.0,  72.0, 224.0); // verde médio                  -> roxo médio
    else if (same(c,  80.0, 232.0, 144.0)) o = col(168.0, 104.0, 240.0); // verde claro                  -> roxo claro
    else if (same(c, 152.0, 224.0, 184.0)) o = col(200.0, 160.0, 240.0); // verde bem claro              -> lilás
    else if (same(c, 192.0, 240.0, 208.0)) o = col(224.0, 200.0, 248.0); // quase branco esverdeado      -> lilás claríssimo

    // Resultado final do pixel:
    //   v_vColour  -> respeita o blend e o alpha do draw_sprite_ext
    //   o          -> a cor (trocada ou original)
    //   base.a     -> mantém a transparência original do sprite
    gl_FragColor = v_vColour * vec4(o, base.a);
}