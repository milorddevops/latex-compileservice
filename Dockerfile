FROM thomasweise/docker-texlive-full:1.0

COPY requirements.txt ./requirements.txt

# Исправление репозиториев для EOL Ubuntu версий
RUN sed -i 's|http://archive.ubuntu.com/ubuntu|http://old-releases.ubuntu.com/ubuntu|g' /etc/apt/sources.list && \
    sed -i 's|http://security.ubuntu.com/ubuntu|http://old-releases.ubuntu.com/ubuntu|g' /etc/apt/sources.list || true

# Установка системных пакетов и настройка локали
RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -qy --no-install-recommends \
        python3 \
        python3-pip \
        locales \
        && \
    # Генерация русской локали
    sed -i '/ru_RU.UTF-8/s/^# //g' /etc/locale.gen && \
    locale-gen ru_RU.UTF-8 && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Установка русских пакетов LaTeX через tlmgr
RUN tlmgr option -- autobackup 0 || true && \
    tlmgr update --self --no-verify-repo || true && \
    (tlmgr install --no-verify-repo collection-langcyrillic || echo "Warning: collection-langcyrillic installation failed") && \
    (tlmgr install --no-verify-repo babel-russian || echo "Warning: babel-russian installation failed") && \
    (tlmgr install --no-verify-repo cm-super || echo "Warning: cm-super installation failed") && \
    echo "LaTeX Russian packages installation completed"

# Установка Python зависимостей
RUN python3 -m pip install --no-cache-dir -r requirements.txt && \
    mkdir -p /working && \
    mkdir -p /var/www/app

ENV LC_ALL=ru_RU.UTF-8
ENV LANG=ru_RU.UTF-8
ENV CELERY_LOG_LEVEL=info
ENV COMPONENT=web
ENV FLASK_ENV=production

COPY ./ /var/www/app

CMD ["/var/www/app/run.sh"]