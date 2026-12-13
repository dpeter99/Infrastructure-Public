set no-exit-message
set quiet
set shell := ['bash', '-euo', 'pipefail', '-c']
set script-interpreter := ['bash', '-euo', 'pipefail']
set default-list
set default-script

# justfile_dir() is the repo root (the root justfile); source_directory() is
# this folder, where the charts are.
out_dir := justfile_dir() + '/.out/charts'

[doc('Render a chart with its test-values.yaml into .out/charts/<chart>')]
[group('charts')]
template chart='aper-app':
    just log info "Rendering chart" chart "{{ chart }}" output "{{ out_dir }}/{{ chart }}"
    rm -rf "{{ out_dir }}/{{ chart }}"
    helm template test "{{ source_directory() }}/{{ chart }}" \
        --namespace test \
        --values "{{ source_directory() }}/{{ chart }}/test-values.yaml" \
        --output-dir "{{ out_dir }}"
