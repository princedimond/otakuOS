# Syncs NetBird peer mesh IPs into a custom DNS zone via the management API,
# so <peer-hostname>.aquaticservers.com resolves to the mesh IP on every host
# that receives the zone. The zone is non-authoritative: names without a
# record fall through to upstream DNS (Cloudflare), so public names keep working.
#
# Prereq: the zone below must exist once (dashboard -> DNS -> Zones), distributed
# to the groups your peers belong to. Records are managed by this service; the
# zone itself is not.
{ ... }:
{
  flake.modules.nixos.netbird-sync =
  { config, pkgs, ... }:
  {
    age.secrets.netbird-apikey.file = ../../secrets/netbird-apikey.age;

    systemd.services.netbird-dns-sync = {
      description = "Sync NetBird peer IPs into the custom DNS zone";
      path = [ pkgs.curl pkgs.jq ];
      serviceConfig = {
        Type = "oneshot";
        LoadCredential = "pat:${config.age.secrets.netbird-apikey.path}";
      };
      script = ''
        set -euo pipefail

        api=https://netbird.otakuproductions.com/api
        zone=otakuproductions.com

        auth="Authorization: Token $(cat "$CREDENTIALS_DIRECTORY/pat")"
        call() { curl -fsS -H "$auth" -H 'Content-Type: application/json' "$@"; }

        zid=$(call "$api/dns/zones" | jq -er --arg z "$zone" \
          '.[] | select(.domain == $z) | .id') || {
          echo "netbird-dns-sync: zone '$zone' not found - create it in the dashboard (DNS -> Zones) or check the API/PAT" >&2
          exit 1
        }

        # Desired state: <label>.<zone> <mesh-ip> for every peer that has a DNS
        # label. The API returns dns_label as the peer FQDN (label + account DNS
        # domain), so take the first label; peers without a label are skipped.
        want=$(call "$api/peers" | jq -r --arg z "$zone" \
'.[] | select((.dns_label // "") != "") | "\(.dns_label | split(".")[0]).\($z) \(.ip)"' | sort)

        records=$(call "$api/dns/zones/$zid/records")

        # Records this sync owns: A records pointing into the mesh (100.64.0.0/10),
        # excluding wildcard names - those are hand-maintained (e.g. *.mainsrv for Caddy).
        have=$(jq -r '.[]
          | select(.type == "A")
          | select(.content | startswith("100."))
          | select((.name | startswith("*.")) | not)
          | "\(.name) \(.content)"' <<<"$records" | sort)

        # Remove stale records first, so changed IPs don't collide.
        comm -13 <(echo "$want") <(echo "$have") | while read -r name ip; do
          [ -n "$name" ] || continue
          rid=$(jq -r --arg n "$name" --arg c "$ip" \
            '.[] | select(.name == $n and .content == $c) | .id' <<<"$records")
          [ -n "$rid" ] || continue
          call -X DELETE "$api/dns/zones/$zid/records/$rid" >/dev/null
        done

        # Add missing records.
        comm -23 <(echo "$want") <(echo "$have") | while read -r name ip; do
          [ -n "$name" ] || continue
          jq -n --arg n "$name" --arg c "$ip" \
            '{name: $n, type: "A", content: $c, ttl: 300}' |
            call -X POST --data-binary @- "$api/dns/zones/$zid/records" >/dev/null
        done

        echo "netbird-dns-sync: synced $(wc -l <<<"$want") peer record(s) for zone $zone"
      '';
    };

    systemd.timers.netbird-dns-sync = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnBootSec = "2min";
        OnUnitActiveSec = "5min";
      };
    };
  };
}
