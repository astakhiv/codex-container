agent() {
    local project="$(pwd -P)"
    if [[ "$project" == / || "$project" == "${HOME:A}" ]]; then
        echo "Open a project folder first." >&2
        return 1
    fi
    container run --rm -it \
        --memory 6G \
        -v "$project:/workspace" \
        -w /workspace \
        codex-agent
}
