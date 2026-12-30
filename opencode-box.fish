function opencode-box --description "Startet OpenCode isoliert im Docker-Container für das aktuelle Verzeichnis"
    docker run --rm -it \
      --network=host \
      --user (id -u):(id -g) \
      --read-only \
      --tmpfs /tmp:exec \
      -e HOME=/tmp \
      -v ~/.config/opencode/opencode.json:/tmp/.config/opencode/opencode.json:ro \
      -v (pwd):/workspace \
      opencode-sandbox
end

