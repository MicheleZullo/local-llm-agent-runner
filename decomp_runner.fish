#!/usr/bin/env fish
cd ~/Applications/skyrim_decomp
while true
    for title in (gh issue list --repo Mudcrab-Team/skyrim_decomp --assignee @me --state open --json title --jq ".[].title")
        set -l rva (string match -r "0x[0-9a-fA-F]+" -- $title)
        if test -n "$rva"
            ./sr release $rva >/dev/null 2>&1
        end
    end
    git checkout main >/dev/null 2>&1
    git fetch upstream >/dev/null 2>&1
    git reset --hard upstream/main >/dev/null 2>&1
    git clean -fd >/dev/null 2>&1
    set -l next_out (./sr next --max-size 120 2>&1)
    if string match -q "*claimable now: 0 claimable*" -- $next_out
        echo "[$(date +%H:%M:%S)] Aktuell 0 freie Funktionen unter 120B – warte 60s..."
        sleep 60
        continue
    end
    echo "=== Freie Funktion gefunden! Starte Durchlauf: $(date) ==="
    opencode run --print-logs "Run ./sr next --max-size 120 first and pick the SMALLEST unclaimed function (lowest byte size) shown in the output without give-ups. Claim and start it with ./sr claim <rva> --model qwen3:30b-a3b and ./sr start <rva> --profile cheap. Edit ONLY files inside reconstruction/ (NEVER touch tools/ or create verifier/ or new header files with different casing). Ensure the leading comment of the .cpp file has '// Code origin: original reconstruction from the pinned image listing', and match it with ./sr compare (max 5 tries). If it matches (PASS), submit immediately with ./sr submit --drafted-by '<YOUR_GITHUB_HANDLE>, assisted by qwen3:30b-a3b'. If it still fails after 5 tries, record the blocker with ./sr giveup <rva> --reason '<short technical mismatch reason>' and submit the give-up record with ./sr submit --drafted-by '<YOUR_GITHUB_HANDLE>, assisted by qwen3:30b-a3b'. Do not ask questions."
    sleep 5
end
