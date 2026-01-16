{{/*
Expand the name of the chart.
*/}}
{{- define "latex-compileservice.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "latex-compileservice.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "latex-compileservice.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "latex-compileservice.labels" -}}
helm.sh/chart: {{ include "latex-compileservice.chart" . }}
{{ include "latex-compileservice.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "latex-compileservice.selectorLabels" -}}
app.kubernetes.io/name: {{ include "latex-compileservice.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Redis URL helper
*/}}
{{- define "latex-compileservice.redisUrl" -}}
{{- if .Values.env.REDIS_URL }}
{{- .Values.env.REDIS_URL }}
{{- else if .Values.redis.enabled }}
{{- printf "redis://:@%s-redis:6379/0" (include "latex-compileservice.fullname" .) }}
{{- else }}
{{- printf "redis://:@localhost:6379/0" }}
{{- end }}
{{- end }}

{{/*
Service Account Name
*/}}
{{- define "latex-compileservice.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "latex-compileservice.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}
