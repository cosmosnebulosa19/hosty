# modify-hosts.ps1
# Portable - colócalo en una USB y ejecútalo en cualquier equipo Windows
# Relaunch con privilegios si es necesario

# --- relanzar como admin si no lo es ---
$curIdentity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($curIdentity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Start-Process -FilePath "powershell" -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"" + $MyInvocation.MyCommand.Path + "`"" -Verb RunAs
    exit
}

$hostsPath = Join-Path $env:windir "System32\drivers\etc\hosts"

if (-not (Test-Path $hostsPath)) {
    Write-Error "No se encontró el archivo hosts en: $hostsPath"
    exit 1
}

# Backup
$timestamp = (Get-Date).ToString("yyyyMMdd_HHmmss")
$backupPath = "$hostsPath.bak.$timestamp"
Copy-Item -Path $hostsPath -Destination $backupPath -Force
Write-Host "Backup creado en: $backupPath"

# --- Lista de entradas a agregar (exacta, tal como la enviaste) ---
$entries = @(
"127.0.0.1 netflix.com",
"127.0.0.1 www.netflix.com",
"127.0.0.1 api.netflix.com",
"127.0.0.1 assets.nflxext.com",
"127.0.0.1 assets.nflximg.net",
"127.0.0.1 nrdp.nccp.netflix.com",
"127.0.0.1 nflxvideo.net",
"127.0.0.1 nflxso.net",
"127.0.0.1 nflxext.com",
"127.0.0.1 nflximg.net",
"127.0.0.1 disneyplus.com",
"127.0.0.1 www.disneyplus.com",
"127.0.0.1 bamgrid.com",
"127.0.0.1 cdn.registerdisney.go.com",
"127.0.0.1 dssott.com",
"127.0.0.1 disney.demdex.net",
"127.0.0.1 starott.com",
"127.0.0.1 bam.nr-data.net",
"127.0.0.1 primevideo.com",
"127.0.0.1 www.primevideo.com",
"127.0.0.1 atv-ext.amazon.com",
"127.0.0.1 atv-ps.amazon.com",
"127.0.0.1 fls-na.amazon.com",
"127.0.0.1 media-amazon.com",
"127.0.0.1 amazonvideo.com",
"127.0.0.1 avodmp4s3ww-a.akamaihd.net",
"127.0.0.1 max.com",
"127.0.0.1 www.max.com",
"127.0.0.1 hbomax.com",
"127.0.0.1 play.hbomax.com",
"127.0.0.1 cdn.hbomax.com",
"127.0.0.1 hbomaxcdn.com",
"127.0.0.1 hbomaxdash.s.llnwi.net",
"127.0.0.1 hulu.com",
"127.0.0.1 www.hulu.com",
"127.0.0.1 cdn.hulu.com",
"127.0.0.1 play.hulu.com",
"127.0.0.1 assetshuluimcom-a.akamaihd.net",
"127.0.0.1 youtube.com",
"127.0.0.1 www.youtube.com",
"127.0.0.1 m.youtube.com",
"127.0.0.1 ytimg.com",
"127.0.0.1 s.ytimg.com",
"127.0.0.1 i.ytimg.com",
"127.0.0.1 youtubei.googleapis.com",
"127.0.0.1 youtube.googleapis.com",
"127.0.0.1 tv.youtube.com",
"127.0.0.1 tv.apple.com",
"127.0.0.1 video.apple.com",
"127.0.0.1 itunes.apple.com",
"127.0.0.1 edge.api.brightcove.com",
"127.0.0.1 np-edge.itunes.apple.com",
"127.0.0.1 paramountplus.com",
"127.0.0.1 www.paramountplus.com",
"127.0.0.1 peacocktv.com",
"127.0.0.1 www.peacocktv.com",
"127.0.0.1 starplus.com",
"127.0.0.1 www.starplus.com",
"127.0.0.1 cdn.starott.com",
"127.0.0.1 twitch.tv",
"127.0.0.1 www.twitch.tv",
"127.0.0.1 player.twitch.tv",
"127.0.0.1 static.twitchcdn.net",
"127.0.0.1 cdn.twitch.tv",
"127.0.0.1 vod-secure.twitch.tv",
"127.0.0.1 pubsub-edge.twitch.tv",
"127.0.0.1 kick.com",
"127.0.0.1 www.kick.com",
"127.0.0.1 stream.kick.com",
"127.0.0.1 cdn.kick.com",
"127.0.0.1 video.kickcdn.com",
"127.0.0.1 crunchyroll.com",
"127.0.0.1 www.crunchyroll.com",
"127.0.0.1 static.crunchyroll.com",
"127.0.0.1 beta-api.crunchyroll.com",
"127.0.0.1 prod-api.crunchyroll.com",
"127.0.0.1 funimation.com",
"127.0.0.1 www.funimation.com",
"127.0.0.1 static.funimation.com",
"127.0.0.1 hidive.com",
"127.0.0.1 www.hidive.com",
"127.0.0.1 cdn.hidive.com",
"127.0.0.1 videos.hidive.com",
"127.0.0.1 animeflv.net",
"127.0.0.1 www.animeflv.net",
"127.0.0.1 animeflv.io",
"127.0.0.1 animeflv.to",
"127.0.0.1 flvanime.net",
"127.0.0.1 www.flvanime.net",
"127.0.0.1 animeflv.sx",
"127.0.0.1 animeflv.bz",
"127.0.0.1 animeflv.lat",
"127.0.0.1 animeflv2.net",
"127.0.0.1 jkanime.net",
"127.0.0.1 www.jkanime.net",
"127.0.0.1 jkanime.com",
"127.0.0.1 animeid.tv",
"127.0.0.1 www.animeid.tv",
"127.0.0.1 animeid.io",
"127.0.0.1 animeidonline.com",
"127.0.0.1 animefenix.tv",
"127.0.0.1 www.animefenix.tv",
"127.0.0.1 animefenix.com",
"127.0.0.1 animefenix.io",
"127.0.0.1 animeyt.tv",
"127.0.0.1 www.animeyt.tv",
"127.0.0.1 animeyt.online",
"127.0.0.1 animeblix.com",
"127.0.0.1 www.animeblix.com",
"127.0.0.1 tioanime.com",
"127.0.0.1 www.tioanime.com",
"127.0.0.1 tioanime.tv",
"127.0.0.1 tioanime.net",
"127.0.0.1 animeonline.ninja",
"127.0.0.1 www.animeonline.ninja",
"127.0.0.1 animeonlineninja.com",
"127.0.0.1 animemovil2.com",
"127.0.0.1 www.animemovil2.com",
"127.0.0.1 animemovil.io",
"127.0.0.1 animeflvapp.net",
"127.0.0.1 www.animeflvapp.net",
"127.0.0.1 animeflv.cl",
"127.0.0.1 animeflv.re",
"127.0.0.1 animeflv.ws",
"127.0.0.1 animeflv.li",
"127.0.0.1 animeflv.vc",
"127.0.0.1 animeworld.tv",
"127.0.0.1 www.animeworld.tv",
"127.0.0.1 animeonline.cc",
"127.0.0.1 animeid.live",
"127.0.0.1 monoschinos.com",
"127.0.0.1 www.monoschinos.com",
"127.0.0.1 monoschinos2.com",
"127.0.0.1 animeflv.pe",
"127.0.0.1 animeflv.biz",
"127.0.0.1 animeshd.net",
"127.0.0.1 www.animeshd.net",
"127.0.0.1 animeyt.io",
"127.0.0.1 animesub.com",
"127.0.0.1 animesup.biz",
"127.0.0.1 animefenix.net",
"127.0.0.1 spotify.com",
"127.0.0.1 www.spotify.com",
"127.0.0.1 open.spotify.com",
"127.0.0.1 api.spotify.com",
"127.0.0.1 audio-fa.scdn.co",
"127.0.0.1 scdn.co",
"127.0.0.1 spoti.fi",
"127.0.0.1 music.youtube.com",
"127.0.0.1 m.youtube.com",
"127.0.0.1 youtube.googleapis.com",
"127.0.0.1 deezer.com",
"127.0.0.1 www.deezer.com",
"127.0.0.1 cdn.deezer.com",
"127.0.0.1 api.deezer.com",
"127.0.0.1 soundcloud.com",
"127.0.0.1 www.soundcloud.com",
"127.0.0.1 api.soundcloud.com",
"127.0.0.1 o.scdn.co",
"127.0.0.1 music.apple.com",
"127.0.0.1 audio-ssl.itunes.apple.com",
"127.0.0.1 streamingaudio.itunes.apple.com",
"127.0.0.1 music.amazon.com",
"127.0.0.1 www.music.amazon.com",
"127.0.0.1 music.amazon.ca",
"127.0.0.1 music.amazon.co.uk",
"127.0.0.1 music.amazon.de",
"127.0.0.1 music.amazon.in",
"127.0.0.1 d3lzcn6mbbadaf.cloudfront.net",
"127.0.0.1 tidal.com",
"127.0.0.1 www.tidal.com",
"127.0.0.1 listen.tidal.com",
"127.0.0.1 api.tidal.com",
"127.0.0.1 pandora.com",
"127.0.0.1 www.pandora.com",
"127.0.0.1 tuner.pandora.com",
"127.0.0.1 audio.pandora.com",
"127.0.0.1 audiomack.com",
"127.0.0.1 www.audiomack.com",
"127.0.0.1 api.audiomack.com",
"127.0.0.1 animeid.me",
"127.0.0.1 animeyt.pro",
"127.0.0.1 animeyt.es",
"127.0.0.1 animeonline.site",
"127.0.0.1 animeonline2.net",
"127.0.0.1 animeao.com",
"127.0.0.1 www.animeao.com",
"127.0.0.1 animelatinohd.com",
"127.0.0.1 www.animelatinohd.com",
"127.0.0.1 animesonehd.com",
"127.0.0.1 www.animesonehd.com",
"127.0.0.1 animesup.net",
"127.0.0.1 www.animesup.net",
"127.0.0.1 animeyt.pe",
"127.0.0.1 animeyt.la",
"127.0.0.1 animeyt.app",
"127.0.0.1 animeyt.mx"
)

# Elimina duplicados dentro de la lista
$entries = $entries | Select-Object -Unique

# Extrae dominios (segunda columna)
$domains = $entries | ForEach-Object { ($_ -split '\s+')[1] }

# Lee archivo actual
$lines = Get-Content -Path $hostsPath -ErrorAction SilentlyContinue

# Elimina líneas previas que contengan cualquiera de los dominios (evita duplicados)
$filtered = $lines | Where-Object {
    $line = $_
    $keep = $true
    foreach ($d in $domains) {
        # Coincidencia segura: busca el dominio como token (comienza/después de espacio/#) y termina en espacio/fin/# 
        $pattern = '(^|\s|#)' + [regex]::Escape($d) + '($|\s|#)'
        if ($line -match $pattern) {
            $keep = $false
            break
        }
    }
    $keep
}

# Inserta un bloque marcado para que sea fácil de identificar / quitar después
$blockStart = "# --- BEGIN BLOQUE AGREGADO POR SCRIPT - $timestamp ---"
$blockEnd   = "# --- END BLOQUE AGREGADO POR SCRIPT ---"

# Construye contenido final
$final = @()
$final += $filtered
$final += ""                          # línea en blanco antes del bloque
$final += $blockStart
$final += $entries
$final += $blockEnd

# Escribe de vuelta (ASCII para evitar BOM)
$final | Out-File -FilePath $hostsPath -Encoding ascii -Force

Write-Host "Entradas agregadas correctamente al archivo hosts."
Write-Host "Backup: $backupPath"

# --- Forzar renovación de IP para que los cambios de hosts se tomen en cuenta en la sesión de red ---
try {
    Write-Host "Ejecutando: ipconfig /release  (esto puede desconectar la red temporalmente)..."
    ipconfig /release | Out-Null
    Start-Sleep -Seconds 2
    Write-Host "Ejecutando: ipconfig /flushdns  (esto puede desconectar la red temporalmente)..."
    ipconfig /flushdns | Out-Null
    Start-Sleep -Seconds 2
    Write-Host "Ejecutando: ipconfig /renew ..."
    ipconfig /renew | Out-Null
    Write-Host "ipconfig /release y /renew completados."
} catch {
    Write-Warning "Error al ejecutar ipconfig release/renew: $_"
    Write-Warning "Puedes ejecutar manualmente: ipconfig /release  &&  ipconfig /renew"
}

Write-Host "Listo."