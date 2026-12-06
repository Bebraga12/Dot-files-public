#!/usr/bin/env bash
# Mostra um Pokémon que combina com a paleta do wallpaper atual (pywal/wallust).
# - Decide a cor pelo próprio wallpaper (cor que mais aparece x saturação), com cache;
#   se não der pra ler a imagem, usa a paleta do pywal (color1..color6).
# - Classifica por matiz (HSL); cada cor tem uma linha evolutiva completa.
# - Cada terminal aberto avança a evolução; wallpaper novo recomeça do 1º estágio.
#
# Uso: pokemon_evolucao.sh            -> mostra o Pokémon
#      pokemon_evolucao.sh --debug    -> mostra cor escolhida / categoria / linha
#      pokemon_evolucao.sh '#RRGGBB'  -> testa uma cor específica (com --debug junto, se quiser)
#      pokemon_evolucao.sh arquivo.png -> testa um wallpaper sem trocar

DEBUG=0
FORCE_HEX=""
FORCE_WALL=""
for a in "$@"; do
    case "$a" in
        --debug) DEBUG=1 ;;
        \#*) FORCE_HEX="$a" ;;
        *) [[ -f "$a" ]] && FORCE_WALL="$a" ;;
    esac
done

source "$HOME/.cache/wal/colors.sh" 2>/dev/null

# ---------- funções de cor ----------
# hex -> "r g b max min croma hue lum sat"
analisa() {
    local hex="${1#\#}"
    local r=$((16#${hex:0:2})) g=$((16#${hex:2:2})) b=$((16#${hex:4:2}))
    local max=$r min=$r
    (( g > max )) && max=$g; (( b > max )) && max=$b
    (( g < min )) && min=$g; (( b < min )) && min=$b
    local c=$((max - min)) h=0
    if (( c > 0 )); then
        if   (( max == r )); then h=$(( (60 * (g - b) / c + 360) % 360 ))
        elif (( max == g )); then h=$(( 60 * (b - r) / c + 120 ))
        else                      h=$(( 60 * (r - g) / c + 240 ))
        fi
    fi
    local l=$(( (max + min) / 2 ))
    local d=$(( 2 * l - 255 )); (( d < 0 )) && d=$(( -d ))
    local den=$(( 255 - d )); (( den < 1 )) && den=1
    local s=$(( 100 * c / den ))   # saturação HSL em %
    echo "$r $g $b $max $min $c $h $l $s"
}

# hex -> categoria
classifica() {
    local R G B MAX MIN C H L S
    read -r R G B MAX MIN C H L S <<<"$(analisa "$1")"
    if (( C < 22 || S < 10 )); then echo cinza                 # preto/branco/cinza
    elif (( H >= 10 && H < 42 && (MAX < 150 || S < 30) )); then echo marrom  # laranja escuro ou apagado (ocre/amarelo escuro fica amarelo)
    elif (( (H < 12 || H >= 345) && L > 170 )); then echo rosa   # vermelho claro = rosado
    elif (( H < 12 || H >= 345 )); then echo vermelho
    elif (( H < 40 ));  then echo laranja
    elif (( H < 66 ));  then echo amarelo
    elif (( H < 172 )); then echo verde   # inclui verde-limão e verde-água
    elif (( H < 198 )); then echo ciano
    elif (( H < 250 )); then echo azul
    elif (( H < 290 )); then echo roxo
    else                     echo rosa
    fi
}

# Recebe linhas "quantidade #RRGGBB" e devolve a categoria que mais pesa.
# Peso de cada cor = quantidade x croma² (cor viva chama mais atenção que área grande apagada);
# cores sem cor (cinza) pesam quantidade x 12², então só vencem se a imagem for quase P&B.
categoria_dominante() {
    declare -A peso=()
    local qtd hex cat c melhor="" max=-1 k
    while read -r qtd hex; do
        [[ "$hex" =~ ^#[0-9A-Fa-f]{6} ]] || continue
        hex="${hex:0:7}"
        cat=$(classifica "$hex")
        read -r _ _ _ _ _ c _ _ _ <<<"$(analisa "$hex")"
        [[ "$cat" == cinza ]] && c=12
        peso[$cat]=$(( ${peso[$cat]:-0} + qtd * c * c ))
    done
    for k in "${!peso[@]}"; do
        (( DEBUG )) && echo "  peso $k = ${peso[$k]}" >&2
        (( peso[$k] > max )) && max=${peso[$k]} && melhor=$k
    done
    echo "${melhor:-cinza}"
}

# ---------- uma linha evolutiva (completa) por cor ----------
declare -A LINHAS
# originais
LINHAS[cinza]="blitzle,zebstrika"
LINHAS[amarelo]="pikachu,raichu"
LINHAS[roxo]="gastly,haunter,gengar"
LINHAS[verde]="snivy,servine,serperior"
LINHAS[laranja]="charmander,charmeleon,charizard"
LINHAS[azul]="squirtle,wartortle,blastoise"
# cores novas
LINHAS[vermelho]="krabby,kingler"
LINHAS[marrom]="swinub,piloswine,mamoswine"
LINHAS[ciano]="spheal,sealeo,walrein"
LINHAS[rosa]="zorua,zoroark"

# ---------- exceções: wallpaper (nome do arquivo) -> categoria fixa ----------
declare -A FIXO
FIXO["misty-mountain-forest-wallpaper-at-dawn.jpg"]=roxo
FIXO["mig25.png"]=roxo

# ---------- decide a cor ----------
# Prioridade: cor passada no teste > cores reais do wallpaper > paleta do pywal.
CACHE="$HOME/.cache/pokemon_cor_cache"
ORIGEM=""
if [[ -n "$FORCE_HEX" ]]; then
    CAT=$(classifica "$FORCE_HEX"); ORIGEM="cor $FORCE_HEX"
else
    WALL="${FORCE_WALL:-$wallpaper}"
    if [[ -n "${FIXO[$(basename "$WALL")]}" ]]; then
        CAT="${FIXO[$(basename "$WALL")]}"; ORIGEM="exceção $WALL"
    elif [[ -f "$WALL" ]] && command -v magick >/dev/null; then
        CHAVE="$WALL $(stat -c %Y "$WALL")"
        if [[ -z "$FORCE_WALL" && -f "$CACHE" && "$(head -n1 "$CACHE")" == "$CHAVE" ]]; then
            CAT=$(sed -n 2p "$CACHE")                     # mesmo wallpaper: usa o cache (rápido)
        else
            CAT=$(magick "$WALL" -resize 150x150 -colors 8 -format %c histogram:info:- 2>/dev/null \
                  | awk '{print $1+0, $3}' | categoria_dominante)
            [[ -z "$FORCE_WALL" ]] && printf '%s\n%s\n' "$CHAVE" "$CAT" >"$CACHE"
        fi
        ORIGEM="wallpaper $WALL"
    else
        CAT=$(for cor in "$color1" "$color2" "$color3" "$color4" "$color5" "$color6"; do echo "1 $cor"; done \
              | categoria_dominante)
        ORIGEM="paleta pywal"
    fi
fi

# ---------- avança a evolução (wallpaper novo volta ao 1º estágio) ----------
LINHA="${LINHAS[$CAT]}"
ASSINATURA=$(printf '%s' "$CAT ${wallpaper} $color1 $color3 $color5" | cksum | cut -d' ' -f1)
IFS=',' read -ra EVOLUCOES <<<"$LINHA"

STATE_FILE="$HOME/.cache/pokemon_evo_state"
INDICE=0
if [[ -z "$FORCE_HEX$FORCE_WALL" && -f "$STATE_FILE" ]]; then
    read -r sig idx <"$STATE_FILE"
    [[ "$sig" == "$ASSINATURA" && "$idx" =~ ^[0-9]+$ ]] && INDICE=$idx   # wallpaper novo -> volta ao 1º estágio
fi
(( INDICE >= ${#EVOLUCOES[@]} )) && INDICE=0

POKEMON="${EVOLUCOES[$INDICE]}"

if (( DEBUG )); then
    echo "origem=$ORIGEM"
    printf 'categoria=%s  linha=%s  estágio=%d -> %s\n' "$CAT" "$LINHA" "$INDICE" "$POKEMON"
fi

pokemon-colorscripts -n "$POKEMON" --no-title

if [[ -z "$FORCE_HEX$FORCE_WALL" ]]; then
    echo "$ASSINATURA $(( (INDICE + 1) % ${#EVOLUCOES[@]} ))" >"$STATE_FILE"
fi
