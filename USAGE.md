# Быстрый старт с Helm Chart для Postgresus

## Установка

### 1. Базовая установка

```bash
# Установка с дефолтными значениями
helm install postgresus ./helm-chart/postgresus -n postgresus --create-namespace

# Проверка статуса
helm status postgresus -n postgresus
kubectl get all -n postgresus
```

### 2. Установка с кастомными значениями

Создайте файл `my-values.yaml`:

```yaml
# Пример кастомизации
image:
  tag: v1.20.0

persistence:
  size: 50Gi

ingress:
  hosts:
    - host: backup.mycompany.com
      paths:
        - path: /
          pathType: Prefix
  tls:
    - secretName: backup-mycompany-tls
      hosts:
        - backup.mycompany.com

resources:
  requests:
    memory: "1Gi"
    cpu: "500m"
  limits:
    memory: "2Gi"
    cpu: "1000m"
```

Установите с вашими значениями:

```bash
helm install postgresus ./helm-chart/postgresus -n postgresus --create-namespace -f my-values.yaml
```

### 3. Dry-run (проверка без установки)

```bash
# Просмотр сгенерированных манифестов
helm template postgresus ./helm-chart/postgresus -n postgresus

# Dry-run установки
helm install postgresus ./helm-chart/postgresus -n postgresus --dry-run --debug
```

## Обновление

```bash
# Обновление с новыми значениями
helm upgrade postgresus ./helm-chart/postgresus -n postgresus -f my-values.yaml

# Обновление только версии образа
helm upgrade postgresus ./helm-chart/postgresus -n postgresus --set image.tag=v1.21.0

# Откат к предыдущей версии
helm rollback postgresus -n postgresus
```

## Управление

```bash
# Просмотр истории релизов
helm history postgresus -n postgresus

# Получить значения текущего релиза
helm get values postgresus -n postgresus

# Получить все значения (включая дефолтные)
helm get values postgresus -n postgresus --all

# Просмотр манифестов текущего релиза
helm get manifest postgresus -n postgresus
```

## Удаление

```bash
# Удаление релиза
helm uninstall postgresus -n postgresus

# Удаление с namespace
helm uninstall postgresus -n postgresus
kubectl delete namespace postgresus
```

## Полезные команды

### Проверка подов

```bash
# Статус подов
kubectl get pods -n postgresus -w

# Логи
kubectl logs -n postgresus -l app=postgresus -f

# Подключение к поду
kubectl exec -it postgresus-0 -n postgresus -- /bin/sh
```

### Проверка хранилища

```bash
# Статус PVC
kubectl get pvc -n postgresus

# Подробная информация
kubectl describe pvc postgresus-storage-postgresus-0 -n postgresus
```

### Проверка сервисов

```bash
# Список сервисов
kubectl get svc -n postgresus

# Проверка Ingress
kubectl get ingress -n postgresus
kubectl describe ingress postgresus-ingress -n postgresus
```

## Типичные сценарии

### Изменение размера хранилища

**Внимание**: Увеличение размера PVC требует поддержки StorageClass.

```bash
# 1. Отредактируйте values
# 2. Обновите релиз
helm upgrade postgresus ./helm-chart/postgresus -n postgresus -f my-values.yaml

# 3. Или вручную отредактируйте PVC
kubectl edit pvc postgresus-storage-postgresus-0 -n postgresus
```

### Миграция данных

```bash
# 1. Создайте backup данных
kubectl exec postgresus-0 -n postgresus -- tar czf /tmp/backup.tar.gz /postgresus-data

# 2. Скопируйте backup
kubectl cp postgresus/postgresus-0:/tmp/backup.tar.gz ./backup.tar.gz

# 3. Удалите старый релиз
helm uninstall postgresus -n postgresus

# 4. Установите новый релиз с новыми настройками
helm install postgresus ./helm-chart/postgresus -n postgresus -f new-values.yaml

# 5. Восстановите данные
kubectl cp ./backup.tar.gz postgresus/postgresus-0:/tmp/backup.tar.gz
kubectl exec postgresus-0 -n postgresus -- tar xzf /tmp/backup.tar.gz -C /
```

### Включение дополнительных нод

```bash
# Увеличение количества реплик (если требуется)
helm upgrade postgresus ./helm-chart/postgresus -n postgresus --set replicaCount=3
```

### Настройка node affinity

Создайте `affinity-values.yaml`:

```yaml
nodeSelector:
  disktype: ssd

affinity:
  podAntiAffinity:
    preferredDuringSchedulingIgnoredDuringExecution:
      - weight: 100
        podAffinityTerm:
          labelSelector:
            matchExpressions:
              - key: app
                operator: In
                values:
                  - postgresus
          topologyKey: kubernetes.io/hostname

tolerations:
  - key: "dedicated"
    operator: "Equal"
    value: "database"
    effect: "NoSchedule"
```

Примените:

```bash
helm upgrade postgresus ./helm-chart/postgresus -n postgresus -f affinity-values.yaml
```

## Отладка

```bash
# Проверка синтаксиса chart
helm lint ./helm-chart/postgresus

# Рендеринг шаблонов
helm template postgresus ./helm-chart/postgresus -n postgresus > rendered.yaml

# События в namespace
kubectl get events -n postgresus --sort-by='.lastTimestamp'

# Описание StatefulSet
kubectl describe statefulset postgresus -n postgresus

# Описание пода
kubectl describe pod postgresus-0 -n postgresus
```

## Backup и Restore чарта

### Создание backup конфигурации

```bash
# Сохранить текущие значения
helm get values postgresus -n postgresus > current-values.yaml

# Сохранить весь релиз
helm get all postgresus -n postgresus > full-release.yaml
```

### Экспорт chart в архив

```bash
# Упаковка chart
helm package ./helm-chart/postgresus

# Результат: postgresus-1.0.0.tgz
```

### Установка из архива

```bash
helm install postgresus postgresus-1.0.0.tgz -n postgresus --create-namespace
```
