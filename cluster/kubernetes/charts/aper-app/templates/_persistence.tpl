{{/* Persistence entries, keyed by volume name. `type` picks the kind:
       pvc            new Longhorn PVC (pvc.yaml), backed up by kopiur
       existingClaim  a PVC made elsewhere, named by `claimName`
       tmp            emptyDir scratch space, `size` caps it
     All entries: path, subPath, containers. */}}

{{/* Name of the PVC a `pvc` entry creates. "config" is named after the
     release (sonarr), the way app-template named it, so a migrated app keeps
     its volume; others are <release>-<name>. `claimName` overrides.
     Takes (name, entry, root). */}}
{{- define "aper-app.claimName" -}}
{{- $name := index . 0 -}}{{- $item := index . 1 -}}{{- $root := index . 2 -}}
{{- $release := include "aper-app.name" $root -}}
{{- $item.claimName | default (ternary $release (printf "%s-%s" $release $name) (eq $name "config")) -}}
{{- end -}}

{{/* The pod volume for an entry. Takes (name, entry, root). */}}
{{- define "aper-app.volume" -}}
{{- $name := index . 0 -}}{{- $item := index . 1 -}}{{- $root := index . 2 -}}
- name: {{ $name }}
{{- if eq $item.type "pvc" }}
  persistentVolumeClaim:
    claimName: {{ include "aper-app.claimName" (list $name $item $root) }}
{{- else if eq $item.type "existingClaim" }}
  persistentVolumeClaim:
    claimName: {{ required (printf "persistence.%s: existingClaim needs claimName" $name) $item.claimName }}
{{- else if eq $item.type "tmp" }}
  emptyDir: {{- with $item.size }}
    sizeLimit: {{ . }}
  {{- else }} {}
  {{- end }}
{{- else }}
{{- fail (printf "persistence.%s: unknown type %q (pvc, existingClaim, tmp)" $name $item.type) }}
{{- end }}
{{- end -}}
