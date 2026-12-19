{{- define "bookstore.frontend.name" -}}
{{- printf "%s-frontend" .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- end }}

{{- define "bookstore.backend.name" -}}
{{- printf "%s-backend" .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- end }}

{{- define "bookstore.frontend.labels" -}}
app.kubernetes.io/name: bookstore
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/component: frontend
{{- end }}

{{- define "bookstore.backend.labels" -}}
app.kubernetes.io/name: bookstore
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/component: backend
{{- end }}
