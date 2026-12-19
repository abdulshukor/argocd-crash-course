{{- define "bookstore.name" -}}
{{- printf "%s-%s" (.root.Release.Name | trunc 47 | trimSuffix "-") .component -}}
{{- end -}}

{{- define "bookstore.selectorLabels" -}}
app.kubernetes.io/name: bookstore
app.kubernetes.io/instance: {{ .root.Release.Name | quote }}
app.kubernetes.io/component: {{ .component | quote }}
{{- end -}}

{{- define "bookstore.labels" -}}
{{ include "bookstore.selectorLabels" . }}
helm.sh/chart: {{ printf "%s-%s" .root.Chart.Name .root.Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" | quote }}
app.kubernetes.io/managed-by: {{ .root.Release.Service | quote }}
{{- end -}}

{{- define "bookstore.image" -}}
{{- if .digest -}}
{{- printf "%s@%s" .repository .digest -}}
{{- else -}}
{{- printf "%s:%s" .repository .tag -}}
{{- end -}}
{{- end -}}

{{- define "bookstore.probe" -}}
{{- if eq .mode "http" }}
httpGet:
  path: {{ .path | quote }}
  port: http
{{- else }}
tcpSocket:
  port: http
{{- end }}
periodSeconds: {{ .periodSeconds }}
timeoutSeconds: {{ .timeoutSeconds }}
failureThreshold: {{ .failureThreshold }}
{{- end -}}
