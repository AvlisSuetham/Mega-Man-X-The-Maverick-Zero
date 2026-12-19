// ============================================================
// sh_zero_nightmare.fsh  (fragment shader)
// Roda UMA VEZ PARA CADA PIXEL desenhado do sprite.
// Ele lê a cor do pixel e decide: "troco por outra ou deixo igual?"
//
// Paleta do Zero Nightmare tirada da referência (Zero_Nightmare.png):
//   corpo (escuro -> claro): 582090  7840B0  9868B8  B890C8
//   cabelo / pele:           C088C0  A858A8  C070C0  D0A0C8
//   metais:                  582090  5870B8  60C0E0  E0C0D8
//   gema:                    30D870
//   espada (arco do golpe):  cinza, do escuro ao quase branco
//
// DOIS MODOS, escolhidos pelo uniform u_shot (definido no GML):
//   u_shot = 0  ->  modo ARMADURA: troca cor por cor (a tabela abaixo)
//   u_shot = 1  ->  modo TIRO: pinta tudo em escala de cinza pelo brilho
// O modo tiro existe porque os tiros usam o branco F0F0F0, que na armadura
// vira lilás. Com o u_shot ligado, a tabela é ignorada e o tiro fica cinza.
// ============================================================

// Variáveis que vêm do vertex shader (.vsh). Não mexa nelas.
varying vec2 v_vTexcoord;   // posição do pixel dentro da textura do sprite
varying vec4 v_vColour;     // cor/alpha do draw (o c_white e o alpha do draw_sprite_ext)

// Vem do GML: 0 = desenhando a armadura do Zero, 1 = desenhando um tiro.
uniform float u_shot;


// ------------------------------------------------------------
// same(): pergunta "a cor 'a' é igual a (r,g,b)?"
// Os valores são de 0 a 255 (os mesmos que você vê num editor de imagem).
// Usei "< 0.5" de margem para evitar erro de arredondamento do computador.
// ------------------------------------------------------------
bool same(vec3 a, float r, float g, float b)
{
    return abs(a.r - r) < 0.5 && abs(a.g - g) < 0.5 && abs(a.b - b) < 0.5;
}


// ------------------------------------------------------------
// col(): converte uma cor de 0..255 para 0..1.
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
    vec3 c = floor(base.rgb * 255.0 + 0.5);

    // "o" é a cor de saída. Começa igual à original:
    // se nenhuma regra abaixo casar, o pixel fica como estava
    // (efeitos do tiro, brilhos etc. continuam com a cor original).
    vec3 o = base.rgb;

    // --------------------------------------------------------
    // TABELA DE TROCAS
    // Formato:  same(c, R, G, B)  ->  cor ORIGINAL (vermelho)
    //           col(R, G, B)      ->  cor NOVA (nightmare)
    // --------------------------------------------------------

    // ---------------- TIROS (u_shot = 1): tudo em escala de cinza ----------------
    // Mede o brilho do pixel (0 = preto, 1 = branco; o verde pesa mais que o azul)
    // e o coloca entre um cinza escuro (bordas) e um quase branco (miolo).
    // Funciona em qualquer tiro, mesmo os que não estão na tabela.
    // AJUSTE: mude as duas cores para deixar o tiro mais escuro ou mais claro.
    if (u_shot > 0.5) {
        float lum = dot(base.rgb, vec3(0.299, 0.587, 0.114));
        o = mix(col(56.0, 56.0, 64.0), col(252.0, 252.0, 255.0), lum);
    }

    // ---------------- ARMADURA (u_shot = 0) ----------------
    else if (same(c,  96.0,   0.0,   0.0)) o = col( 88.0,  32.0, 144.0); // vermelho escuro -> roxo escuro (sombra)
    else if (same(c, 144.0,   0.0,   0.0)) o = col(120.0,  64.0, 176.0); // vermelho médio  -> roxo
    else if (same(c, 240.0,  16.0,   0.0)) o = col(152.0, 104.0, 184.0); // vermelho forte  -> lilás (cor principal da armadura)
    else if (same(c, 232.0, 104.0, 104.0)) o = col(184.0, 144.0, 200.0); // rosa claro      -> lilás claro (brilho)

    // ---------------- METAIS / CONTORNO ----------------
    else if (same(c,  32.0,  40.0,  72.0)) o = col( 88.0,  32.0, 144.0); // contorno        -> roxo escuro
    else if (same(c,  96.0, 104.0, 128.0)) o = col( 88.0, 112.0, 184.0); // cinza azulado   -> azul
    else if (same(c, 168.0, 176.0, 200.0)) o = col( 96.0, 192.0, 224.0); // metal claro     -> ciano
    else if (same(c, 240.0, 240.0, 240.0)) o = col(224.0, 192.0, 216.0); // branco          -> lilás quase branco

    // ---------------- GEMAS ----------------
    else if (same(c,  64.0, 192.0, 112.0)) o = col( 48.0, 216.0, 112.0); // verde           -> verde mais vivo
    else if (same(c,  24.0, 120.0,  40.0)) o = col( 48.0, 216.0, 112.0); // verde escuro    -> verde
    else if (same(c,   0.0, 128.0, 248.0)) o = col( 48.0, 216.0, 112.0); // azul (gema)     -> verde

    // ---------------- CABELO E PELE ----------------
    else if (same(c, 232.0, 200.0,  56.0)) o = col(192.0, 136.0, 192.0); // amarelo (cabelo) -> lilás rosado
    else if (same(c, 152.0,  88.0,  64.0)) o = col(168.0,  88.0, 168.0); // marrom (sombra)  -> magenta escuro
    else if (same(c, 200.0, 128.0,  96.0)) o = col(192.0, 112.0, 192.0); // pele sombreada   -> magenta
    else if (same(c, 240.0, 192.0, 144.0)) o = col(208.0, 160.0, 200.0); // pele             -> lilás claro

    // ---------------- ESPADA (arco do golpe): verde -> cinza (como no MMX6) ----------------
    else if (same(c,  40.0, 184.0,  88.0)) o = col( 88.0,  88.0,  96.0); // verde escuro (borda externa) -> cinza escuro
    else if (same(c,  56.0, 200.0, 112.0)) o = col(120.0, 120.0, 128.0); // verde médio                  -> cinza médio
    else if (same(c,  80.0, 232.0, 144.0)) o = col(160.0, 160.0, 168.0); // verde claro                  -> cinza claro
    else if (same(c, 152.0, 224.0, 184.0)) o = col(200.0, 200.0, 208.0); // verde bem claro              -> cinza muito claro
    else if (same(c, 192.0, 240.0, 208.0)) o = col(232.0, 232.0, 240.0); // quase branco esverdeado      -> quase branco

    // Resultado final do pixel:
    //   v_vColour  -> respeita o blend e o alpha do draw_sprite_ext
    //   o          -> a cor (trocada ou original)
    //   base.a     -> mantém a transparência original do sprite
    gl_FragColor = v_vColour * vec4(o, base.a);
}
