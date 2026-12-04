#!/usr/bin/env bash
# iPhone e iPad sul Mac dell'utente (dal 4 dicembre 2026, CLAUDE.md › Regole di sviluppo): fa ciò che fa il job «ios»
# del workflow, ma un pezzo alla volta per gli 8 GB del MacBook. Prima la compilazione per il simulatore, poi un
# simulatore alla volta: azzerato come uno nuovo, avviato senza finestra, installazione, prove, istantanee e
# spegnimento. Niente gira in parallelo.
#
# Uso, dalla cartella del progetto (o da una sua copia, per esempio quella del «prima»):
#   bash Supporto/iOS/locale.sh <cartella schermate> [--prove] [--solo-iphone | --solo-ipad] [--senza-build]
#   <cartella schermate>  dove vanno iphone/{chiaro,scuro} e ipad/{chiaro,scuro}, per esempio Schermate/dopo/ios
#   --prove               anche le prove nel simulatore (sull'iPhone tutte, sull'iPad risorse e realtà aumentata)
#   --senza-build         usa build/Prisma-iOS/Prisma.app già assemblata
# La compilazione è `swift build` con la tripla del simulatore, file per file come costruisci-mac.sh, nella cartella
# build/ios-spm (separata da .build del Mac): pesa meno sulla memoria. In release ricompila ogni volta tutti i
# file (circa 13 minuti sul MacBook M1, 4 dicembre 2026), come la build del Mac. Non xcodebuild: sui pacchetti in
# release compila tutto il modulo in un colpo solo (un processo, molta memoria, niente compilazione per parti), anche
# con SWIFT_COMPILATION_MODE=singlefile (4 dicembre 2026).
# I simulatori «prisma-iphone» (iPhone 17 Pro) e «prisma-ipad» (iPad Pro 13-inch M5) sono quelli del workflow: si
# creano la prima volta sul runtime iOS più recente e poi si riusano, azzerati a ogni giro.
set -euo pipefail
cd "$(dirname "$0")/../.."

if [ $# -lt 1 ]; then
    echo "Uso: $0 <cartella schermate> [--prove] [--solo-iphone | --solo-ipad] [--senza-build]" >&2
    exit 2
fi
USCITA="$1"; shift
PROVE=0; COMPILA=1; DISPOSITIVI="iphone ipad"
for a in "$@"; do
    case "$a" in
        --prove) PROVE=1 ;;
        --senza-build) COMPILA=0 ;;
        --solo-iphone) DISPOSITIVI="iphone" ;;
        --solo-ipad) DISPOSITIVI="ipad" ;;
        *) echo "Opzione sconosciuta: $a" >&2; exit 2 ;;
    esac
done
case "$USCITA" in /*) ;; *) USCITA="$PWD/$USCITA" ;; esac
APP=build/Prisma-iOS/Prisma.app

if [ "$COMPILA" = 1 ]; then
    echo "▸ Compilo per il simulatore (release, file per file)…"
    mkdir -p build
    SDK="$(xcrun --sdk iphonesimulator --show-sdk-path)"
    OPZIONI=(-c release --triple "$(uname -m)-apple-ios17.0-simulator" --sdk "$SDK" --scratch-path build/ios-spm
             -Xswiftc -no-whole-module-optimization)
    compila() { swift build "${OPZIONI[@]}" > build/ios.log 2>&1; }
    errori() {
        echo "✗ Compilazione non riuscita (elenco completo in build/ios.log):" >&2
        grep -E '(^|: )(fatal )?error:' build/ios.log | sort -u | head -40 >&2 || true
        exit 1
    }
    # Come in costruisci-mac.sh: la build file per file in release cerca il file delle dipendenze della compilazione
    # «tutto insieme» (Prisma-primary.d), che non nasce; un file vuoto basta. Si crea prima, e se la build lo chiede
    # altrove («unable to open dependencies file (<percorso>)») si crea lì e si riprova una volta.
    OGGETTI="build/ios-spm/out/Intermediates.noindex/Prisma.build/Release-iphonesimulator/Prisma-p.build/Objects-normal/$(uname -m)"
    mkdir -p "$OGGETTI" && touch "$OGGETTI/Prisma-primary.d"
    if ! compila; then
        MANCANTE="$(grep -oE "unable to open dependencies file [('][^)']+[)']" build/ios.log | head -1 \
            | sed -E "s/^unable to open dependencies file [('](.*)[)']$/\1/" || true)"
        [ -n "$MANCANTE" ] || errori
        mkdir -p "$(dirname "$MANCANTE")" && touch "$MANCANTE"
        compila || errori
    fi
    PROD="$(swift build "${OPZIONI[@]}" --show-bin-path)"
    test -x "$PROD/Prisma" || { echo "✗ La compilazione non ha prodotto $PROD/Prisma" >&2; exit 1; }
    bash Supporto/iOS/assembla.sh "$PROD" "$APP"
fi
test -d "$APP" || { echo "✗ Manca $APP: lancia senza --senza-build" >&2; exit 1; }

# Il runtime iOS più recente che va bene per iPhone e iPad (a pari versione quello con più modelli: alcuni runtime
# valgono per un solo modello)
RUNTIME="$(xcrun simctl list runtimes -j | jq -r '[.runtimes[] | select(.platform=="iOS" and .isAvailable)]
    | sort_by([(.version | split(".") | map(tonumber)), (.supportedDeviceTypes | length)]) | last | .identifier')"
[ -n "$RUNTIME" ] && [ "$RUNTIME" != null ] || { echo "✗ Nessun runtime iOS: serve il simulatore di Xcode" >&2; exit 1; }

# L'udid del simulatore con quel nome, creato se non c'è
simulatore() {
    local nome="$1" tipo="$2" udid id
    udid="$(xcrun simctl list devices -j | jq -r --arg n "$nome" --arg r "$RUNTIME" \
        '.devices[$r] // [] | map(select(.name == $n and .isAvailable)) | first | .udid // empty')"
    if [ -z "$udid" ]; then
        id="$(xcrun simctl list devicetypes -j | jq -r --arg n "$tipo" '.devicetypes[] | select(.name == $n) | .identifier')"
        [ -n "$id" ] || { echo "✗ Modello «${tipo}» non disponibile" >&2; return 1; }
        udid="$(xcrun simctl create "$nome" "$id" "$RUNTIME")"
    fi
    echo "$udid"
}

ACCESO=""
spegni() { [ -n "$ACCESO" ] && xcrun simctl shutdown "$ACCESO" > /dev/null 2>&1 || true; ACCESO=""; }
# L'esito dello script resta quello vero anche dopo lo spegnimento
trap 'esito=$?; spegni; exit $esito' EXIT

ESITO=0
for d in $DISPOSITIVI; do
    if [ "$d" = iphone ]; then U="$(simulatore prisma-iphone 'iPhone 17 Pro')"; else U="$(simulatore prisma-ipad 'iPad Pro 13-inch (M5)')"; fi
    echo "▸ ${d} (${U}): azzero, avvio e installo…"
    xcrun simctl shutdown "$U" > /dev/null 2>&1 || true
    xcrun simctl erase "$U"
    ACCESO="$U"
    xcrun simctl bootstatus "$U" -b > /dev/null
    xcrun simctl install "$U" "$APP"
    if [ "$PROVE" = 1 ]; then
        echo "▸ ${d}: prove…"
        if [ "$d" = iphone ]; then bash Supporto/iOS/prove.sh "$U" || ESITO=1
        else bash Supporto/iOS/prove.sh "$U" verifica-risorse prova-realta || ESITO=1; fi
    fi
    echo "▸ ${d}: istantanee in ${USCITA}/${d}…"
    bash Supporto/iOS/istantanee.sh "$U" "$USCITA/$d" || ESITO=1
    spegni
done

if [ "$ESITO" = 0 ]; then echo "✓ iPhone e iPad: fatto (${USCITA})"; else echo "✗ Qualcosa non è riuscito: vedi sopra" >&2; fi
exit "$ESITO"
