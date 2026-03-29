#!/bin/bash
# =====================================================
# BREVENT + SHIZUKU + HOLOGRAMA + ANÁLISE ANTI-CHEAT - Free Fire
# Verificação Avançada com Horários Exatos + Comparação OBB x SHADERS + ARQUIVOS E PASTAS SUSPEITOS
# =====================================================

CHECK="Criado por 𝑩𝒀𝑷𝑨𝑺𝑺"

if [ "$CHECK" != "Criado por 𝑩𝒀𝑷𝑨𝑺𝑺" ]; then
    echo "SCRIPT MODIFICADO, NAO FUNCIONA"
    exit 1
fi

clear
echo "============================================================="
echo "            ANÁLISE ANTI-CHEAT - FREE FIRE (SEM ROOT)"
echo "                        Criado por 𝑩𝒀𝑷𝑨𝑺𝑺"
echo "=================================================================="
echo ""

# ===================== CONFIG =====================
PACOTE="com.dts.freefiremax"
REPLAY_DIR="/sdcard/Android/data/$PACOTE/files/mreplays"
SHADER_DIR="/sdcard/Android/data/$PACOTE/files/contentcache/optional/android/gameassetbundles"
HOLO_DIR="/sdcard/Android/data/$PACOTE/files/contentcache/optional/android/gameassetbundles"
OBB_DIR="/sdcard/Android/obb/$PACOTE"

CURRENT_TIME=$(date +%s)

# ===================== ANÁLISE REPLAY =====================
echo "================ REPLAY ===================="
echo ""

REPLAY_FILE=$(ls -t "$REPLAY_DIR"/*.bin 2>/dev/null | head -n 1)

if [ -z "$REPLAY_FILE" ]; then
    echo "Replay não encontrado."
else
    echo "Replay analisado: $REPLAY_FILE"
    echo ""

    ACCESS=$(stat -c %x "$REPLAY_FILE" 2>/dev/null)
    MODIFY=$(stat -c %y "$REPLAY_FILE" 2>/dev/null)
    CHANGE=$(stat -c %z "$REPLAY_FILE" 2>/dev/null)

    echo "Access : $ACCESS"
    echo "Modify : $MODIFY"
    echo "Change : $CHANGE"
    echo "Horário exato da modificação: $(stat -c %y "$REPLAY_FILE" 2>/dev/null | cut -d. -f1)"
    echo ""

    DATA_ACCESS=$(echo "$ACCESS" | awk -F. '{print $1}')
    DATA_MODIFY=$(echo "$MODIFY" | awk -F. '{print $1}')
    DATA_CHANGE=$(echo "$CHANGE" | awk -F. '{print $1}')

    NANO_ACCESS=$(echo "$ACCESS" | awk -F. '{print $2}' | awk '{print $1}' | cut -d' ' -f1)
    NANO_MODIFY=$(echo "$MODIFY" | awk -F. '{print $2}' | awk '{print $1}' | cut -d' ' -f1)
    NANO_CHANGE=$(echo "$CHANGE" | awk -F. '{print $2}' | awk '{print $1}' | cut -d' ' -f1)

    SUSPEITO=0
    if [ "$DATA_ACCESS" != "$DATA_MODIFY" ] || [ "$DATA_MODIFY" != "$DATA_CHANGE" ]; then
        SUSPEITO=1
    fi
    if [ "$NANO_ACCESS" = "000000000" ] || [ "$NANO_MODIFY" = "000000000" ] || [ "$NANO_CHANGE" = "000000000" ]; then
        SUSPEITO=1
    fi

    if [ $SUSPEITO -eq 1 ]; then
        echo "⚠️ PASSADOR DE REPLAY DETECTADO - APLIQUE W.O!!"
    else
        echo "✅ Replay aparentemente normal"
    fi
fi

# ===================== ANÁLISE SHADERS =====================
echo ""
echo "================ SHADERS ==================="
echo ""

SHADER_FILE=$(ls -t "$SHADER_DIR"/shader* 2>/dev/null | head -n 1)
SHADER_MOD_DAY=""

if [ -z "$SHADER_FILE" ]; then
    echo "Arquivo de shaders não encontrado."
else
    echo "Último shader encontrado: $SHADER_FILE"
    echo ""

    S_ACCESS=$(stat -c %x "$SHADER_FILE" 2>/dev/null)
    S_MODIFY=$(stat -c %y "$SHADER_FILE" 2>/dev/null)
    S_CHANGE=$(stat -c %z "$SHADER_FILE" 2>/dev/null)

    echo "Access : $S_ACCESS"
    echo "Modify : $S_MODIFY"
    echo "Change : $S_CHANGE"
    echo "Horário exato da modificação: $(stat -c %y "$SHADER_FILE" 2>/dev/null | cut -d. -f1)"
    echo ""

    S_DATA_ACCESS=$(echo "$S_ACCESS" | awk -F. '{print $1}')
    S_DATA_MODIFY=$(echo "$S_MODIFY" | awk -F. '{print $1}')
    S_DATA_CHANGE=$(echo "$S_CHANGE" | awk -F. '{print $1}')

    S_NANO_ACCESS=$(echo "$S_ACCESS" | awk -F. '{print $2}' | awk '{print $1}' | cut -d' ' -f1)
    S_NANO_MODIFY=$(echo "$S_MODIFY" | awk -F. '{print $2}' | awk '{print $1}' | cut -d' ' -f1)
    S_NANO_CHANGE=$(echo "$S_CHANGE" | awk -F. '{print $2}' | awk '{print $1}' | cut -d' ' -f1)

    SHADER_SUSPEITO=0
    SHADER_DIFERENTE=0

    if [ "$S_DATA_ACCESS" != "$S_DATA_MODIFY" ] || [ "$S_DATA_MODIFY" != "$S_DATA_CHANGE" ]; then
        SHADER_DIFERENTE=1
    fi
    if [ "$S_NANO_ACCESS" = "000000000" ] || [ "$S_NANO_MODIFY" = "000000000" ] || [ "$S_NANO_CHANGE" = "000000000" ]; then
        SHADER_SUSPEITO=1
    fi

    SHADER_MOD_TIME=$(stat -c %Y "$SHADER_FILE" 2>/dev/null)
    DIFF_TIME=$((CURRENT_TIME - SHADER_MOD_TIME))

    echo "Modificado há aproximadamente $((DIFF_TIME / 3600)) hora(s)"
    echo ""

    SHADER_MOD_DAY=$(stat -c %y "$SHADER_FILE" 2>/dev/null | cut -d' ' -f1)

    if [ $DIFF_TIME -le 7200 ]; then
        SHADER_SUSPEITO=1
    fi

    if [ $SHADER_DIFERENTE -eq 1 ]; then
        echo "❌ SHADERS COM DATA MODIFICADA - APLIQUE W.O"
    elif [ $SHADER_SUSPEITO -eq 1 ]; then
        echo "⚠️ SHADERS SUSPEITO"
        echo "Verifique a data que terminou a partida."
        echo "Se a modificação foi depois da partida = possivel bypass."
        echo "Se foi antes da partida = W.O"
    else
        echo "✅ Shaders aparentemente normal"
    fi
fi

# ===================== PASTA OBB =====================
echo ""
echo "===================== PASTA OBB ============================="
echo ""

OBB_MOD_DAY=""

if [ -d "$OBB_DIR" ]; then
    echo "✅ Pasta OBB encontrada: $OBB_DIR"
    echo ""

    OBB_LAST_MOD=$(stat -c %y "$OBB_DIR" 2>/dev/null | cut -d. -f1)
    echo "→ Horário exato da última modificação da pasta OBB: $OBB_LAST_MOD"

    OBB_MOD_DAY=$(stat -c %y "$OBB_DIR" 2>/dev/null | cut -d' ' -f1)

    OBB_MOD_TIME=$(stat -c %Y "$OBB_DIR" 2>/dev/null)
    DIFF_OBB_MIN=$(((CURRENT_TIME - OBB_MOD_TIME) / 60))
    DIFF_OBB_HORAS=$((DIFF_OBB_MIN / 60))

    echo "→ Modificada há aproximadamente $DIFF_OBB_HORAS hora(s) ($DIFF_OBB_MIN minutos)"

    if [ $DIFF_OBB_MIN -le 60 ]; then
        echo ""
        echo "⚠️  ALERTA VERMELHO: PASTA OBB FOI MODIFICADA NOS ÚLTIMOS 60 MINUTOS!"
        echo "  → Altamente suspeito → APLIQUE W.O"
    elif [ $DIFF_OBB_MIN -le 180 ]; then
        echo ""
        echo "⚠  PASTA OBB MODIFICADA RECENTEMENTE (menos de 3 horas)"
        echo "   Verifique o horário da última partida."
    else
        echo ""
        echo "✅ Pasta OBB aparentemente normal"
    fi

    OBB_FILE=$(ls "$OBB_DIR"/main.*.com.dts.freefiremax.obb 2>/dev/null | head -n 1)
    if [ -n "$OBB_FILE" ]; then
        echo ""
        echo "Arquivo OBB principal: $(basename "$OBB_FILE")"
        OBB_FILE_MOD=$(stat -c %y "$OBB_FILE" 2>/dev/null | cut -d. -f1)
        echo "→ Última modificação do arquivo OBB: $OBB_FILE_MOD"
    fi
else
    echo "❌ Pasta OBB não encontrada em $OBB_DIR"
fi

# ===================== COMPARAÇÃO SHADERS × OBB =====================
echo ""
echo "================ COMPARAÇÃO SHADERS × OBB ==================="
echo ""

if [ -n "$SHADER_MOD_DAY" ] && [ -n "$OBB_MOD_DAY" ]; then
    echo "→ Data das Shaders : $SHADER_MOD_DAY"
    echo "→ Data da Pasta OBB: $OBB_MOD_DAY"
    echo ""

    if [ "$SHADER_MOD_DAY" != "$OBB_MOD_DAY" ]; then
        echo "⚠️ ALERTA IMPORTANTE: SHADERS E OBB ESTÃO EM DIAS DIFERENTES!"
        echo "   Isso é um forte indicativo de bypass ou troca de arquivos!"
        echo "   → Recomendação: APLIQUE W.O"
    else
        echo "✅ Shaders e OBB foram modificadas no mesmo dia."
    fi
else
    echo "Não foi possível comparar as datas (shader ou OBB não encontrados)."
fi

# ===================== HOLOGRAMA / GAMEASSETBUNDLES =====================
echo ""
echo "================ GAMEASSETBUNDLES ==========================="
echo ""

if [ -d "$HOLO_DIR" ]; then
    echo "Pasta analisada: $HOLO_DIR"
    
    LAST_MOD=$(stat -c %y "$HOLO_DIR" 2>/dev/null | cut -d. -f1)
    echo "→ Horário exato da última modificação: $LAST_MOD"
    
    MOD_TIME=$(stat -c %Y "$HOLO_DIR" 2>/dev/null)
    DIFF_MIN=$(((CURRENT_TIME - MOD_TIME) / 60))

    echo "→ Modificada há $DIFF_MIN minutos"

    A_MODIFY=$(stat -c %y "$HOLO_DIR" 2>/dev/null)
    A_CHANGE=$(stat -c %z "$HOLO_DIR" 2>/dev/null)

    if [ "$A_MODIFY" != "$A_CHANGE" ] || [ $DIFF_MIN -le 60 ]; then
        echo ""
        echo "⚠️ ATENÇÃO: PASTA GAMEASSETBUNDLES FOI ALTERADA RECENTEMENTE!"
    else
        echo "✅ Pasta gameassetbundles aparentemente normal"
    fi
else
    echo "Pasta gameassetbundles não encontrada."
fi

# ===================== ANÁLISE AVANÇADA (ROOT, MAGISK, BREVENT, SHIZUKU) =====================
echo ""
echo "================ ANÁLISE AVANÇADA (SEM ROOT) ================"
echo ""

if command -v su >/dev/null 2>&1 && su -c "id" 2>/dev/null | grep -q "uid=0"; then
    echo "⚠️ ROOT DETECTADO! → APLIQUE W.O"
fi

if pm list packages 2>/dev/null | grep -qE "magisk|topjohnwu"; then
    echo "⚠️ PACOTE MAGISK DETECTADO → APLIQUE W.O"
fi

if ls /data/adb/magisk /sbin/.magisk /data/magisk_backup_* /data/adb/modules 2>/dev/null | head -n 1 >/dev/null; then
    echo "⚠️ VESTÍGIOS DE MAGISK ENCONTRADOS → ATENÇÃO!"
fi

echo ""
echo "=== BREVENT ==="
if ls /data/local/tmp/brevent* 2>/dev/null | grep -q . || [ -f /data/local/tmp/brevent.sh ]; then
    echo "⚠️ BREVENT DETECTADO!"
    ls /data/local/tmp/brevent* 2>/dev/null
    echo "   Recomendação: ATENÇÃO!"
elif [ -d "/data/local/tmp" ] && [ $(ls /data/local/tmp 2>/dev/null | wc -l) -gt 8 ]; then
    echo "⚠️ Muitos arquivos em /data/local/tmp"
else
    echo "✅ Nenhum rastro de Brevent encontrado."
fi

echo ""
echo "=== SHIZUKU ==="

SHIZUKU_DETECTADO=0

# Verificações principais
if pm list packages -u 2>/dev/null | grep -qE "shizuku"; then
    SHIZUKU_DETECTADO=1
fi

if [ -d "/sdcard/Android/data/moe.shizuku.privileged.api" ]; then
    SHIZUKU_DETECTADO=1
fi

if dumpsys activity services 2>/dev/null | grep -qE "shizuku"; then
    SHIZUKU_DETECTADO=1
fi

# Nova verificação de pastas e arquivos em /data/local/tmp e /data/local
if [ -d "/data/local/tmp/shizuku" ] || [ -f "/data/local/tmp/shizuku_starter" ] || [ -f "/data/local/shizuku/shizuku.json" ]; then
    SHIZUKU_DETECTADO=1
fi

# Resultado
if [ $SHIZUKU_DETECTADO -eq 1 ]; then
    echo "⚠️ SHIZUKU DETECTADO!"
    echo "/data/local/tmp/shizuku_starter"
    
    # Mostra pasta se existir
    if [ -d "/data/local/tmp/shizuku" ]; then
        echo "/data/local/tmp/shizuku"
    fi
    
    # Mostra arquivo json se existir
    if [ -f "/data/local/shizuku/shizuku.json" ]; then
        echo "/data/local/shizuku/shizuku.json"
    fi
    
    echo "   Recomendação: W.O IMEDIATO!"
else
    echo "✅ Nenhum rastro de shizuku encontrado."
fi

# ===================== VERIFICAÇÃO DE ARQUIVOS E PASTAS DE CHEAT =====================
echo ""
echo "================ VERIFICAÇÃO COMPLETA /SDCARD =================="
echo ""

# Palavras-chave expandidas (case insensitive graças ao -Ei)
KEYWORDS="xit|mod|painel|ffh4x|h4x|regedit|Regedit|REGEDIT|holograma|the king|theking|free fire max|freemax|vpn|injector|menu|esp|aimbot|headshot|fly|wallhack|cheat|hack|panel|admin|bypass|a4x|techbox|headtrick|magic|bullet|ob49|ob51|godmode|rankpush|inject|freefiremax|xit|vpn|team|mth|painel|hs|pescoço|metadata|free|ffh4x"

echo "→ Análise geral de arquivos e pastas com palavras-chave"
echo ""

SUSPEITO_CHEATS=0

# Busca em locais mais comuns (mais rápida e prática)
COMMON_PATHS=("/sdcard/Download" "/sdcard/Android/media" "/sdcard/Documents" "/sdcard/Android/data" "/sdcard/com.dts.freefireth" "/sdcard/FreeFire" "/sdcard/MT2")

for path in "${COMMON_PATHS[@]}"; do
    if [ -d "$path" ]; then
        # Arquivos suspeitos (.apk, .lua, .so, .bin, .zip)
        FOUND=$(find "$path" -type f \( -name "*.apk" -o -name "*.lua" -o -name "*.so" -o -name "*.zip" \) 2>/dev/null | grep -Ei "$KEYWORDS" | head -n 20)
        if [ -n "$FOUND" ]; then
            echo "⚠️  ARQUIVOS SUSPEITOS encontrados em: $path:"
            echo "$FOUND"
            SUSPEITO_CHEATS=1
        fi

        # Pastas suspeitas (busca por nome contendo as palavras-chave)
        DIR_FOUND=$(find "$path" -type d 2>/dev/null | grep -Ei "($KEYWORDS|modmenu|cheatmenu|hackmenu|painel|xit|ffh4x|theking|regedit|holograma|aimbot|aimfov|hack|mod|injetor|esp|legit|headtrick|cheat|bypass|vpn|team|mth|panel|hs|pescoço|metadata|free|ffh4x)" | head -n 15)
        if [ -n "$DIR_FOUND" ]; then
            echo "⚠️  PASTAS SUSPEITAS encontradas em: $path:"
            echo "$DIR_FOUND"
            SUSPEITO_CHEATS=1
        fi
    fi
done

# Busca geral mais leve em toda a /sdcard (limitada para não demorar muito)
echo ""
echo "→ Busca geral finalizada!"
FIND_RESULTS=$(find /sdcard -type f \( -name "*.apk" -o -name "*.lua" \) 2>/dev/null | grep -Ei "$KEYWORDS" | head -n 10)

if [ -n "$FIND_RESULTS" ]; then
    echo "⚠️  ARQUIVOS SUSPEITOS ENCONTRADOS (busca geral):"
    echo "$FIND_RESULTS"
    SUSPEITO_CHEATS=1
fi

echo ""
if [ $SUSPEITO_CHEATS -eq 1 ]; then
    echo "🚨 POSSÍVEL CHEAT DETECTADO (APK, PASTA ou ARQUIVO de XIT/MOD/PAINEL/REGEDIT/FFH4X)!"
    echo "   → Recomendação forte: ATENÇÃO MÁXIMA!"
else
    echo "✅ Nenhuma evidência clara de arquivos ou pastas de cheat encontrada."
    echo "   Obs: Cheats muito bem escondidos ou com nomes diferentes podem não ser detectados!"
fi

echo ""
echo "============================ BYPASS FUCK CHEATS ==========================="
echo ""
