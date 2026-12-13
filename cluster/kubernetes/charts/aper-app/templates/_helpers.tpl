{{/* Resources are named after the release */}}
{{- define "aper-app.name" -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/* Labels the Deployment selects pods by. Never change these on a live app:
     a Deployment's selector is immutable. `controller` matches app-template's
     selector, so apps moved from it upgrade in place. */}}
{{- define "aper-app.selectorLabels" -}}
app.kubernetes.io/name: {{ include "aper-app.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/controller: {{ include "aper-app.name" . }}
{{- end -}}

{{- define "aper-app.labels" -}}
{{ include "aper-app.selectorLabels" . }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- /* Flux versions an ExternalArtifact chart 0.1.0+<digest>; "+" is not
       allowed in a label value */}}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end -}}

{{/* The Secret holding a container's API key: (container name, root context) */}}
{{- define "aper-app.apiKeySecret" -}}
{{- printf "%s-%s-api-key" (include "aper-app.name" (index . 1)) (index . 0) -}}
{{- end -}}


{{/* The app's HTTP port: `port`, or the first container's arr.port.
     Empty when neither is set (then no Service is made). */}}
{{- define "aper-app.port" -}}
{{- $port := .Values.port -}}
{{- if not $port -}}
  {{- range .Values.containers -}}
    {{- if and (not $port) .arr -}}
      {{- $port = .arr.port -}}
    {{- end -}}
  {{- end -}}
{{- end -}}
{{- /* default "": a nil $port would print "<no value>", which is truthy */ -}}
{{- $port | default "" -}}
{{- end -}}

{{/* https://<subdomain>.<domain> host of the route */}}
{{- define "aper-app.host" -}}
{{- $domain := required "domain is required with route: set `domain: ${SECRET_DOMAIN}` in the HelmRelease values" .Values.domain -}}
{{- $route := .Values.route | default dict -}}
{{- printf "%s.%s" ($route.subdomain | default (include "aper-app.name" .)) $domain -}}
{{- end -}}
