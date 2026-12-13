{{/* gethomepage.dev annotations for the route, from `route.homepage`:
       homepage:
         group: Media          # required: the dashboard section
         description: TV shows
         name: Sonarr          # default: release name, capitalised
         icon: sonarr.png      # default: <release>.png
         widget: sonarr        # widget type; see below
         widgetKey: true       # key without an api_key (app makes its own)
     The widget gets the in-cluster Service URL, and, when a container has an
     `api_key` or widgetKey is set, key {{HOMEPAGE_VAR_<TYPE>_API_KEY}}: Homepage
     fills that from its own env (apps/default/homepage externalsecret).
     Takes (homepage, root, port). */}}
{{- define "aper-app.homepageAnnotations" -}}
{{- $homepage := index . 0 -}}{{- $root := index . 1 -}}{{- $port := index . 2 -}}
{{- $name := include "aper-app.name" $root -}}

gethomepage.dev/enabled: "true"
gethomepage.dev/group: {{ required "route.homepage.group is required" $homepage.group | quote }}
gethomepage.dev/name: {{ $homepage.name | default (title $name) | quote }}
gethomepage.dev/icon: {{ $homepage.icon | default (printf "%s.png" $name) | quote }}

{{- with $homepage.description }}
gethomepage.dev/description: {{ . | quote }}
{{- end }}

gethomepage.dev/href: {{ printf "https://%s" (include "aper-app.host" $root) | quote }}
gethomepage.dev/pod-selector: {{ printf "app.kubernetes.io/name=%s" $name | quote }}

{{- with $homepage.widget }}
gethomepage.dev/widget.type: {{ . | quote }}
gethomepage.dev/widget.url: {{ printf "http://%s.%s.svc.cluster.local:%s" $name $root.Release.Namespace $port | quote }}
{{- $hasApiKey := $homepage.widgetKey }}
{{- range $root.Values.containers }}{{ if .api_key }}{{ $hasApiKey = true }}{{ end }}{{ end }}
{{- if $hasApiKey }}
gethomepage.dev/widget.key: {{ printf "{{HOMEPAGE_VAR_%s_API_KEY}}" (upper .) | quote }}
{{- end }}
{{- end }}

{{- end -}}
