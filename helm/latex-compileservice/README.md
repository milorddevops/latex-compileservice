# LaTeX Compile Service Helm Chart

Helm chart для развертывания LaTeX Compile Service в Kubernetes с поддержкой русского языка.

## Описание

Этот Helm chart развертывает LaTeX Compile Service, который предоставляет REST API для компиляции LaTeX документов в PDF. Сервис включает:

- **Web** - Flask приложение с REST API
- **Worker** - Celery worker для обработки задач компиляции
- **Beat** - Celery beat scheduler для очистки истекших сессий
- **Redis** - Сервер Redis для очередей и хранения сессий (опционально)

## Требования

- Kubernetes 1.19+
- Helm 3.0+
- PersistentVolume для хранения рабочих файлов (если включено)

## Установка

### Базовая установка

```bash
helm install latex-compileservice ./helm/latex-compileservice
```

### Установка с кастомными значениями

```bash
helm install latex-compileservice ./helm/latex-compileservice -f my-values.yaml
```

### Установка в конкретный namespace

```bash
helm install latex-compileservice ./helm/latex-compileservice --namespace latex --create-namespace
```

## Обновление

```bash
helm upgrade latex-compileservice ./helm/latex-compileservice
```

## Удаление

```bash
helm uninstall latex-compileservice
```

## Конфигурация

### Образ

```yaml
image:
  repository: matthewjarvis/latex-compileservice
  tag: latest
  pullPolicy: IfNotPresent
```

### Реплики

```yaml
web:
  replicas: 1

worker:
  replicas: 1

beat:
  replicas: 1  # Должен быть только один экземпляр
```

### Ресурсы

```yaml
web:
  resources:
    requests:
      memory: "512Mi"
      cpu: "250m"
    limits:
      memory: "2Gi"
      cpu: "1000m"
```

### Локаль (русский язык)

```yaml
env:
  LC_ALL: "ru_RU.UTF-8"
  LANG: "ru_RU.UTF-8"
```

### Redis

По умолчанию Redis развертывается вместе с приложением. Если у вас есть внешний Redis, отключите встроенный и укажите URL:

```yaml
redis:
  enabled: false

env:
  REDIS_URL: "redis://:@your-redis-host:6379/0"
```

### Service (ClusterIP, NodePort, LoadBalancer)

По умолчанию используется `ClusterIP`. Для доступа через NodePort:

```yaml
service:
  type: NodePort
  port: 5000
  targetPort: 5000
  nodePort: 30080  # Опционально
```

Для LoadBalancer:

```yaml
service:
  type: LoadBalancer
  port: 5000
  targetPort: 5000
```

### Ingress (опционально)

Ingress по умолчанию отключен. Для включения:

```yaml
ingress:
  enabled: true
  className: "nginx"
  hosts:
    - host: latex.yourdomain.com
      paths:
        - path: /
          pathType: Prefix
  tls:
    - secretName: latex-tls
      hosts:
        - latex.yourdomain.com
```

**Примечание:** Ingress и NodePort можно использовать одновременно, если это необходимо.

### Persistent Volume

Для постоянного хранения рабочих файлов:

```yaml
persistence:
  enabled: true
  storageClass: "standard"
  accessMode: ReadWriteOnce
  size: 10Gi
```

### INSTANCE_KEY

Важно для мульти-инстансных развертываний. Если несколько инстансов используют один Redis, каждый должен иметь уникальный `INSTANCE_KEY`:

```yaml
env:
  INSTANCE_KEY: "instance-1-unique-key"
```

### Security Context

Для повышения безопасности:

```yaml
securityContext:
  enabled: true
  runAsUser: 1000
  runAsGroup: 1000
  fsGroup: 1000

podSecurityContext:
  enabled: true
  runAsNonRoot: true
```

### Pod Disruption Budget

Для защиты от неожиданных остановок:

```yaml
podDisruptionBudget:
  enabled: true
  minAvailable: 1
```

### Автомасштабирование

Для автоматического масштабирования под нагрузкой:

```yaml
autoscaling:
  enabled: true
  minReplicas: 1
  maxReplicas: 10
  targetCPUUtilizationPercentage: 80
  targetMemoryUtilizationPercentage: 80
```

### Service Account

Для использования кастомного service account:

```yaml
serviceAccount:
  create: true
  name: "latex-sa"
  annotations: {}
```

### Image Pull Secrets

Для работы с приватными реестрами:

```yaml
imagePullSecrets:
  - name: my-registry-secret
```

## Примеры использования

### Минимальная конфигурация

```yaml
image:
  repository: your-registry/latex-compileservice
  tag: v1.0.0

service:
  type: ClusterIP
  port: 5000
```

### Доступ через NodePort

```yaml
service:
  type: NodePort
  port: 5000
  targetPort: 5000
  nodePort: 30080  # Доступ будет на <node-ip>:30080
```

### Доступ через LoadBalancer

```yaml
service:
  type: LoadBalancer
  port: 5000
  targetPort: 5000
```

### Продакшн конфигурация

```yaml
image:
  repository: your-registry/latex-compileservice
  tag: v1.0.0
  pullPolicy: Always

web:
  replicas: 2
  resources:
    requests:
      memory: "1Gi"
      cpu: "500m"
    limits:
      memory: "4Gi"
      cpu: "2000m"

worker:
  replicas: 3
  resources:
    requests:
      memory: "1Gi"
      cpu: "500m"
    limits:
      memory: "4Gi"
      cpu: "2000m"

persistence:
  enabled: true
  storageClass: "fast-ssd"
  size: 50Gi

ingress:
  enabled: true
  className: "nginx"
  hosts:
    - host: latex.production.com
      paths:
        - path: /
          pathType: Prefix
```

## Поддержка русского языка

Сервис настроен с русской локалью `ru_RU.UTF-8` и включает следующие LaTeX пакеты:
- `collection-langcyrillic`
- `babel-russian`
- `cm-super`

Поддерживаемые компиляторы:
- `pdflatex`
- `xelatex`
- `lualatex`

## Troubleshooting

### Проблемы с локалью

Если возникают проблемы с русской локалью, убедитесь, что в Dockerfile правильно настроена генерация локали.

### Проблемы с Redis

Проверьте подключение к Redis:

```bash
kubectl exec -it <redis-pod> -- redis-cli ping
```

### Проблемы с компиляцией

Проверьте логи worker:

```bash
kubectl logs -l component=worker --tail=100
```