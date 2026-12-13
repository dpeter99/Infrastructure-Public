{{/* Liveness, readiness and startup probes from a container's `probes` block:
       probes:
         path: /ping    # HTTP GET path; default /ping with `arr`
         port: 8989     # default arr.port
     Takes (container, index) and is included under the container. */}}
{{- define "aper-app.probes" -}}
{{- $container := index . 0 -}}{{- $i := index . 1 -}}
{{- $probes := $container.probes | default dict -}}
{{- $arr := $container.arr | default dict -}}
{{- $where := printf "containers[%d] (%s)" $i ($container.name | default "app") -}}
{{- $path := $probes.path | default (ternary "/ping" "" (not (empty $arr))) -}}
{{- $port := $probes.port | default $arr.port -}}
{{- $httpGet := dict
    "path" (required (printf "%s: probes.path is required (no arr default)" $where) $path)
    "port" (required (printf "%s: probes.port is required (no arr default)" $where) $port | int)
-}}
livenessProbe:
  httpGet:
    {{- toYaml $httpGet | nindent 4 }}
  periodSeconds: 30
  timeoutSeconds: 5
  failureThreshold: 5
readinessProbe:
  httpGet:
    {{- toYaml $httpGet | nindent 4 }}
  periodSeconds: 10
  timeoutSeconds: 5
  failureThreshold: 5
# Allows up to 10s x 30 = 300s for the first start (database migrations,
# like app-template's default) before liveness takes over
startupProbe:
  httpGet:
    {{- toYaml $httpGet | nindent 4 }}
  periodSeconds: 10
  timeoutSeconds: 5
  failureThreshold: 30
{{- end -}}
