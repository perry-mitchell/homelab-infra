locals {
  # Container image definitions (uri + tag)
  images = {
    adventurelog = {
      uri = "ghcr.io/adventurelog/adventurelog"
      tag = "latest"
    }
    adventurelog_backend = {
      uri = "ghcr.io/seanmorley15/adventurelog-backend"
      tag = "latest"
    }
    adventurelog_frontend = {
      uri = "ghcr.io/seanmorley15/adventurelog-frontend"
      tag = "latest"
    }
    adventurelog_postgis = {
      uri = "postgis/postgis"
      tag = "16-3.5"
    }
    antiquary = {
      uri = "ghcr.io/perry-mitchell/antiquary"
      tag = "1.9.0"
    }
    antiquary_postgres = {
      uri = "postgres"
      tag = "17-alpine"
    }
    atuin = {
      uri = "ghcr.io/atuinsh/atuin"
      tag = "18.24.2"
    }
    atuin_db = {
      uri = "postgres"
      tag = "16"
    }
    # Bitfocus Companion only publishes a floating "latest" stable tag
    companion = {
      uri = "ghcr.io/bitfocus/companion/companion"
      tag = "latest"
    }
    # Custom image built by applications/harvester/scripts/build-companion-satellite-image.sh
    # (append the printed @sha256 digest to the tag after pushing)
    companion_satellite = {
      uri = "ghcr.io/perry-mitchell/homelab-infra/companion-satellite"
      tag = "1.1.1@sha256:9afb4fdfff6c865fce68cfb29eeadff7d996f0a398ac6b5a7741c02f1ddc7b15"
    }
    ddclient = {
      uri = "lscr.io/linuxserver/ddclient"
      tag = "latest"
    }
    faster_whisper = {
      uri = "lscr.io/linuxserver/faster-whisper"
      tag = "latest"
    }
    gitsave = {
      uri = "timwitzdam/gitsave"
      tag = "latest"
    }
    gluetun = {
      uri = "qmcgaw/gluetun"
      tag = "latest"
    }
    healthchecks = {
      uri = "healthchecks/healthchecks"
      tag = "latest"
    }
    healthchecks_db = {
      uri = "mariadb"
      tag = "12"
    }
    homeassistant = {
      uri = "lscr.io/linuxserver/homeassistant"
      tag = "2026.10.2"
    }
    homepage = {
      uri = "ghcr.io/gethomepage/homepage"
      tag = "latest"
    }
    immich_server = {
      uri = "ghcr.io/immich-app/immich-server"
      tag = "v3.3.5"
    }
    immich_ml = {
      uri = "ghcr.io/immich-app/immich-machine-learning"
      tag = "v3.3.5"
    }
    immich_postgres = {
      uri = "ghcr.io/immich-app/postgres"
      tag = "14-vectorchord0.4.3-pgvectors0.3.0@sha256:87c050465fb969a68c7ac23e375e21f4c95cfacd0edce5fa1bc31e63b7891891"
    }
    kimai = {
      uri = "kimai/kimai2"
      tag = "apache"
    }
    kimai_db = {
      uri = "mariadb"
      tag = "12"
    }
    koillection = {
      uri = "koillection/koillection"
      tag = "1.8.4"
    }
    koillection_postgres = {
      uri = "postgres"
      tag = "16"
    }
    kopia = {
      uri = "ghcr.io/imagegenius/kopia"
      tag = "latest"
    }
    maintenant = {
      uri = "ghcr.io/kolapsis/maintenant"
      tag = "latest"
    }
    # Self-hosted Hugging Face model registry (model.delivery)
    model_registry = {
      uri = "ghcr.io/model-delivery/registry"
      tag = "0.6.0"
    }
    mariadb = {
      uri = "mariadb"
      tag = "12"
    }
    mealie = {
      uri = "hkotel/mealie"
      tag = "latest"
    }
    mealie_db = {
      uri = "postgres"
      tag = "16"
    }
    mosquitto = {
      uri = "eclipse-mosquitto"
      tag = "2"
    }
    n8n = {
      uri = "docker.n8n.io/n8nio/n8n"
      tag = "2.45.2"
    }
    # "library/" prefix: Docker Hub official-image path, so the version check
    # script can query the registry. Intentionally one major behind latest -
    # Nextcloud cannot skip majors when upgrading.
    nextcloud = {
      uri = "library/nextcloud"
      tag = "33.0.12-apache"
    }
    nextcloud_db = {
      uri = "mariadb"
      tag = "12"
    }
    overseerr = {
      uri = "lscr.io/linuxserver/overseerr"
      tag = "latest"
    }
    pal1 = {
      uri = "thijsvanloef/palworld-server-docker"
      tag = "v2.8.2"
    }
    paperless_ngx = {
      uri = "paperlessngx/paperless-ngx"
      tag = "latest"
    }
    paperless_db = {
      uri = "mariadb"
      tag = "12"
    }
    piper = {
      uri = "lscr.io/linuxserver/piper"
      tag = "latest"
    }
    postgres = {
      uri = "postgres"
      tag = "16"
    }
    redis = {
      uri = "bitnami/redis"
      tag = "latest"
    }
    prowlarr = {
      uri = "lscr.io/linuxserver/prowlarr"
      tag = "latest"
    }
    qbittorrent = {
      uri = "lscr.io/linuxserver/qbittorrent"
      tag = "latest"
    }
    radarr = {
      uri = "lscr.io/linuxserver/radarr"
      tag = "latest"
    }
    radicale = {
      uri = "11notes/radicale"
      tag = "3.8.3"
    }
    smokeping = {
      uri = "lscr.io/linuxserver/smokeping"
      tag = "latest"
    }
    sonarr = {
      uri = "lscr.io/linuxserver/sonarr"
      tag = "latest"
    }
    tautulli = {
      uri = "lscr.io/linuxserver/tautulli"
      tag = "latest"
    }
    trek = {
      uri = "mauriceboe/trek"
      tag = "4.3.4"
    }
    vaultwarden = {
      uri = "vaultwarden/server"
      tag = "1.37.4"
    }
    webtrees = {
      uri = "nathanvaughn/webtrees"
      tag = "latest"
    }
    webtrees_db = {
      uri = "mariadb"
      tag = "12"
    }
    z2m = {
      uri = "koenkk/zigbee2mqtt"
      tag = "2.14.2"
    }
    pinchflat = {
      uri = "keglin/pinchflat"
      tag = "dev"
    }
    hermes_agent = {
      uri = "nousresearch/hermes-agent"
      tag = "v0.23.4"
    }
    better_email_mcp = {
      uri = "n24q02m/better-email-mcp"
      tag = "1.41.5"
    }
    caldav_mcp = {
      uri = "dockersilas/caldav-streamable-mcp"
      tag = "latest"
    }
    torium_mcp = {
      uri = "ghcr.io/perry-mitchell/homelab-infra/torium"
      tag = "0.1.0@sha256:90b60ef1be491c7bf722268fda3320b9e8e4a8a1b78cb96ad24cf6fbeaef66d5"
    }
    kubernetes_mcp = {
      uri = "quay.io/containers/kubernetes_mcp_server"
      tag = "v0.0.67"
    }
    # Custom image built by applications/harvester/scripts/build-ebay-mcp-image.sh
    # (append the printed @sha256 digest to the tag after pushing)
    ebay_mcp = {
      uri = "ghcr.io/perry-mitchell/homelab-infra/ebay-mcp"
      tag = "2.0.11@sha256:128e91ca700512cad01fd62dec02ca2f296c0544478c8ecbc2cd89d9c57704c2"
    }
    # Custom image built by applications/harvester/scripts/build-gbrain-image.sh
    # (append the printed @sha256 digest to the tag after pushing)
    gbrain = {
      uri = "ghcr.io/perry-mitchell/homelab-infra/gbrain"
      tag = "v0.60.176.0@sha256:bbe0ec28be0221571aa05a2705a734a82af4f5925eb750fa29e48d87d754f51b"
    }
    gbrain_postgres = {
      uri = "pgvector/pgvector"
      tag = "pg16"
    }
    infersec = {
      uri = "rg.nl-ams.scw.cloud/infersec-public/infersec-production/selfhosted"
      tag = "1.92.0"
    }
    # Custom image built by .github/workflows/build-arc-runner.yml (bump tag when the Dockerfile changes)
    arc_runner = {
      uri = "ghcr.io/perry-mitchell/homelab-infra/arc-runner-infersec"
      tag = "1.5.0"
    }
    versity = {
      uri = "versity/versitygw"
      tag = "v1.9.0"
    }
  }
}
