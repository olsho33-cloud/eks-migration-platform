{{/*
[리소스 참조]
values.yaml의 fullnameOverride를 사용한다.
값이 없으면 Chart.yaml의 name을 사용한다.

Deployment, Service, Ingress, HPA에서
동일한 리소스 이름을 사용하기 위한 함수다.
*/}}
{{- define "orders-api.fullname" -}}
{{- default .Chart.Name .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
[리소스 참조]
Deployment selector, Pod labels, Service selector에서 사용한다.

[중요]
기존 Deployment의 selector는 변경할 수 없으므로
현재 사용 중인 app=orders-api 구조를 유지한다.
*/}}
{{- define "orders-api.selectorLabels" -}}
app: {{ include "orders-api.fullname" . }}
{{- end -}}
