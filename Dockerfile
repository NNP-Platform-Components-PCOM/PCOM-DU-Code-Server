# syntax=docker/dockerfile:1.7
FROM ghcr.io/linuxserver/baseimage-ubuntu:jammy

# set version label
ARG BUILD_DATE
ARG VERSION
ARG CODE_RELEASE="4.108.2"
LABEL build_version="Linuxserver.io version:- ${VERSION} Build-date:- ${BUILD_DATE}"
LABEL maintainer="aptalca"
LABEL org.opencontainers.image.title="pcom-du-code-server" \
      org.opencontainers.image.description="code-server with Java, Node.js, Python, Ansible, Maven and Go tooling." \
      org.opencontainers.image.vendor="Nubo Native Platform" \
      org.opencontainers.image.source="https://github.com/NNP-Platform-Components-PCOM/PCOM-DU-Code-Server" \
      org.opencontainers.image.licenses="GPL-3.0-only"

# environment settings
ARG DEBIAN_FRONTEND="noninteractive"
ENV HOME="/config"

ENV TZ=Etc/UTC


#################################################################
RUN echo "**** install runtime dependencies ****"
RUN dpkg --configure --pending
RUN apt update
RUN apt upgrade -y
RUN \
  apt-get install -y \
    git \
    jq \
    libatomic1 \
    nano \
    net-tools \
    netcat \
    sudo \
    curl \
    aptitude \
    wget \
    software-properties-common

#################################################################
# install java, python, maven, nodejs, ansible and go
ARG JAVA_PACKAGE=openjdk-21-jdk
#ARG JAVA_VERSION=
ARG NODEJS_BASE_VERSION=20
ARG ANSIBLE_CORE_VERSION=2.15.4
ARG GO_RELEASE=1.22.1
ARG MAVEN_VERSION=3.9.4
ARG MAVEN_BASE1=https://dlcdn.apache.org/maven/maven-3
ARG MAVEN_BASE2=https://archive.apache.org/dist/maven/maven-3
ARG USER_HOME_DIR="/root"

#>>> openjdk
RUN apt install -y $JAVA_PACKAGE
ENV JAVA_HOME /usr/lib/jvm/java-21-openjdk-amd64

#>>> nodejs
RUN curl -sL https://deb.nodesource.com/setup_${NODEJS_BASE_VERSION}.x | bash -
RUN apt install -y nodejs
RUN aptitude install -y npm

#>>> python3
RUN apt install -y python3
## should install python 3.10.12
RUN apt install -y python3-pip
### should install pip 22.0.2
RUN curl https://bootstrap.pypa.io/get-pip.py -o get-pip.py
RUN python3 get-pip.py --user
### installs pip-23.2.1

#>>> ansible
RUN python3 -m pip install --user ansible-core==$ANSIBLE_CORE_VERSION
RUN apt-add-repository -y ppa:ansible/ansible
RUN apt install -y ansible-core
## ansible collections
RUN ansible-galaxy collection install -f kubernetes.core
RUN ansible-galaxy collection install -f ansible.utils
RUN ansible-galaxy collection install -f community.docker
RUN ansible-galaxy collection install -f community.general
RUN ansible-galaxy collection install -f community.libvirt
## kubectl for running ansible k8s remotely
RUN curl -LO https://storage.googleapis.com/kubernetes-release/release/$(curl -s https://storage.googleapis.com/kubernetes-release/release/stable.txt)/bin/linux/amd64/kubectl
RUN curl -L http://raw.githubusercontent.com/helm/helm/master/scripts/get-helm-3 | bash
RUN mv /kubectl /usr/local/bin/
RUN chmod +x /usr/local/bin/kubectl
RUN pip3 install docker httpie
### installs docker-6.1.3 httpie-3.2.2
RUN pip3 install kubernetes pyyaml
### installs kubernetes-27.2.0

#>>> maven
RUN set -eux; \
    mkdir -p /usr/share/maven /usr/share/maven/ref /tmp/maven-download; \
    MAVEN_NAME="apache-maven-${MAVEN_VERSION}-bin.tar.gz"; \
    MAVEN_URL1="${MAVEN_BASE1}/${MAVEN_VERSION}/binaries/${MAVEN_NAME}"; \
    MAVEN_URL2="${MAVEN_BASE2}/${MAVEN_VERSION}/binaries/${MAVEN_NAME}"; \
    echo "Trying to download Maven from ${MAVEN_URL1}"; \
    if curl -fSL --retry 3 --retry-delay 5 -o /tmp/maven-download/${MAVEN_NAME} "${MAVEN_URL1}"; then \
        echo "Downloaded from primary mirror"; \
    elif curl -fSL --retry 3 --retry-delay 5 -o /tmp/maven-download/${MAVEN_NAME} "${MAVEN_URL2}"; then \
        echo "Downloaded from archive mirror"; \
    else \
        echo "ERROR: failed to download Maven from ${MAVEN_URL1} and ${MAVEN_URL2}" >&2; \
        exit 1; \
    fi; \
    tar -xzf /tmp/maven-download/${MAVEN_NAME} -C /usr/share/maven --strip-components=1; \
    rm -rf /tmp/maven-download; \
    ln -sf /usr/share/maven/bin/mvn /usr/bin/mvn; \
    chmod +x /usr/bin/mvn

ENV MAVEN_HOME=/usr/share/maven
ENV MAVEN_CONFIG="${USER_HOME_DIR}/.m2"

#>>> go
RUN wget https://go.dev/dl/go1.22.1.linux-amd64.tar.gz -O /tmp/go.tar.gz
RUN tar xzvf /tmp/go.tar.gz -C /usr/local
ENV GOROOT /usr/local/go
ENV PATH "$GOROOT/bin:$PATH"

#################################################################

RUN \
  echo "**** install code-server **** $CODE_RELEASE" && \
  if [ -z ${CODE_RELEASE+x} ]; then \
    CODE_RELEASE=$(curl -sX GET https://api.github.com/repos/coder/code-server/releases/latest \
      | awk '/tag_name/{print $4;exit}' FS='[""]' | sed 's|^v||'); \
  fi && \
  echo "CODE_RELEASE = $CODE_RELEASE" && \
  mkdir -p /app/code-server && \
  curl -o \
    /tmp/code-server.tar.gz -L \
    "https://github.com/coder/code-server/releases/download/v${CODE_RELEASE}/code-server-${CODE_RELEASE}-linux-amd64.tar.gz" && \
  tar xf /tmp/code-server.tar.gz -C \
    /app/code-server --strip-components=1
RUN \
  echo "**** clean up ****" && \
  apt autoremove -y curl aptitude software-properties-common wget && \
  apt-get clean && \
  rm -rf \
    /config/* \
    /tmp/* \
    /var/lib/apt/lists/* \
    /var/tmp/*

# add local files
COPY /root /
RUN chmod -R 755 /etc/s6-overlay/s6-rc.d/* /usr/local/bin/*

# install extensions
COPY code-server-extension.txt /
RUN while read -r EXT; do /app/code-server/bin/code-server --extensions-dir /config/extensions --install-extension $EXT; done <code-server-extension.txt

# install the NNP codegen extension from its public GitHub release (checksum verified, no marketplace needed)
ARG NNP_CODEGEN_VERSION=0.2.0
ADD --checksum=sha256:cdefdc030e030c3fc4742f76f1ce53900da899b948b7b03aa4161fd89699bca1 \
    https://github.com/NNP-Platform-Components-PCOM/PCOM-DEV-NNP-Codegen-Extension/releases/download/v${NNP_CODEGEN_VERSION}/nnp-codegen-extn-${NNP_CODEGEN_VERSION}.vsix /tmp/nnp-codegen-extn.vsix
RUN /app/code-server/bin/code-server --extensions-dir /config/extensions --install-extension /tmp/nnp-codegen-extn.vsix \
 && rm -f /tmp/nnp-codegen-extn.vsix

# ports and volumes
EXPOSE 8443


