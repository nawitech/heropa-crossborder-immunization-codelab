# The learner workspace for the Crossborder Immunization codelab.
#
# It holds a JDK, a checkout of the OHS Player Client application with a warm
# Gradle cache, code-server (VS Code in a browser) and the gen-dvc tool that
# prints the vaccination card QR code in the terminal.

FROM eclipse-temurin:21-jdk

LABEL org.opencontainers.image.source="https://github.com/nawitech/heropa-crossborder-immunization-codelab"
LABEL org.opencontainers.image.description="Learner workspace for the Crossborder Immunization codelab"

ARG CODE_SERVER_VERSION=4.145.2
# The OHS Player Client application. Pin PLAYER_REF to a commit once the lab
# changes in the app (Patients entry, registration form, scanner) are in.
ARG PLAYER_REPO=https://github.com/ohs-foundation/player-reference.git
# The branch with the lab changes. Replace with a commit once it is merged.
ARG PLAYER_REF=crossborder-lab

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      ca-certificates curl git inotify-tools less libatomic1 nano vim python3 python3-pip python3-venv \
 && curl -fsSL -o /tmp/code-server.deb \
      "https://github.com/coder/code-server/releases/download/v${CODE_SERVER_VERSION}/code-server_${CODE_SERVER_VERSION}_$(dpkg --print-architecture).deb" \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y /tmp/code-server.deb \
 && rm -rf /tmp/code-server.deb /var/lib/apt/lists/*

# gen-dvc needs these four.
RUN pip install --no-cache-dir --break-system-packages pycose cbor2 base45 "qrcode[pil]"

RUN (id ubuntu >/dev/null 2>&1 && userdel -r ubuntu || true) \
 && useradd --create-home --uid 1000 --shell /bin/bash learner \
 && chmod 755 /home/learner

USER learner
WORKDIR /home/learner
ENV CODELAB_DIR=/home/learner/player-reference

# For a local test, ./local-player.sh puts a copy of the app in player-local/.
# README.md is only there so the COPY has one file to match when it is absent.
COPY --chown=learner:learner README.md player-local* /tmp/player-local/
RUN if [ -d /tmp/player-local/player-reference ]; then \
      mv /tmp/player-local/player-reference player-reference \
      && cd player-reference && git init -q -b "$PLAYER_REF" \
      && git add -A \
      && git -c user.name="Codelab lab" -c user.email="lab@localhost" commit -q -m "Local copy of the app"; \
    else \
      git clone -q "$PLAYER_REPO" player-reference \
      && cd player-reference && git checkout -q "$PLAYER_REF"; \
    fi
RUN cd player-reference \
 && printf '.vscode/\nkotlin-js-store/\n' >> .git/info/exclude \
 && printf '\n# Added by the lab. Rebuilds only what an edit changed, and fits in 8 GB of memory\n# by compiling inside the Gradle process instead of a second 6 GB daemon.\nkotlin.incremental.wasm=true\nkotlin.compiler.execution.strategy=in-process\norg.gradle.jvmargs=-Xmx4g -Dfile.encoding=UTF-8 -XX:+UseParallelGC -XX:MaxMetaspaceSize=1g\n' >> gradle.properties

# The checkout already carries the IG's Questionnaire, PlanDefinition and
# ConceptMap in its configs folder. They are copied again here so the lab
# always starts from the files in ig/, which the published IG is built from.
COPY --chown=learner:learner ig/input/resources /tmp/ig-resources
RUN cd /tmp/ig-resources \
 && cp Questionnaire-PatientRegistration.json PlanDefinition-OnesaInfantSchedule.json ConceptMap-ProductToOnesaEpi.json \
       "$CODELAB_DIR/shared/src/commonMain/composeResources/files/configs/" \
 && cd "$CODELAB_DIR" && chmod -R a+rX shared/src && git add -A \
 && { git -c user.name="Codelab lab" -c user.email="lab@localhost" commit -q -m "Start the lab from the IG files" || true; }

# The lab issuer key is made here, once, and its public half goes into the
# app's trust list before the app is built. gen-dvc signs with the private
# half, which stays in ~/.dvc.
COPY --chmod=755 workspace/bin/gen-dvc /usr/local/bin/gen-dvc
RUN gen-dvc --export-trust "$CODELAB_DIR/shared/src/webMain/resources/trust-list.json"

# Warm the Gradle cache, and leave the app built so the App preview shows it
# as soon as the lab starts.
RUN cd "$CODELAB_DIR" \
 && ./gradlew --no-daemon --console=plain -q :shared:wasmJsBrowserDevelopmentExecutableDistribution

RUN code-server --install-extension mathiasfrohlich.Kotlin

COPY --chown=learner:learner workspace/ide/settings.json /home/learner/.local/share/code-server/User/settings.json
COPY --chown=learner:learner workspace/ide/bashrc        /home/learner/.bashrc.codelab
RUN echo '. ~/.bashrc.codelab' >> /home/learner/.bashrc

USER root
COPY workspace/ide/codelab-guide /opt/codelab/guide-ext
RUN jar --create --no-manifest --file /opt/codelab/codelab-guide.vsix -C /opt/codelab/guide-ext . \
 && chmod 644 /opt/codelab/codelab-guide.vsix \
 && mkdir -p /opt/codelab/guide
USER learner
RUN code-server --install-extension /opt/codelab/codelab-guide.vsix

COPY --chown=learner:learner workspace/solutions /opt/codelab/solutions
COPY --chmod=755 workspace/bin/ /usr/local/bin/

EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/workspace-entrypoint"]
