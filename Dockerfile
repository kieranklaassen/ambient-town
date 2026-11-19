# syntax=docker/dockerfile:1
# check=error=true

# This Dockerfile is designed for production, not development. Use with Kamal (see DEPLOYING.md) or build'n'run by hand:
# docker build -t ambient_live .
# docker run -d -p 80:80 -e RAILS_MASTER_KEY=<value from config/master.key> -e OWNER_PASSWORD=<yours> -e APP_HOSTS=localhost --name ambient_live ambient_live

# For a containerized dev environment, see Dev Containers: https://guides.rubyonrails.org/getting_started_with_devcontainer.html

# Make sure RUBY_VERSION matches the Ruby version in .ruby-version
ARG RUBY_VERSION=3.4.13
# The published image the patched Ruby is compiled over (see the block below FROM).
ARG RUBY_BASE_VERSION=3.4.2
FROM docker.io/library/ruby:$RUBY_BASE_VERSION-slim AS base
# Ruby 3.4.13 is compiled from its release tarball over the ruby:$RUBY_BASE_VERSION-slim
# image, because docker.io/library/ruby:3.4.13-slim is not published yet. It fixes the
# Regexp and String vulnerabilities of 2026-11-18 (https://www.ruby-lang.org/en/news/2026/11/18/multiple-vulnerabilities-in-regexp-and-string/).
# When that image is out: delete this block and RUBY_BASE_VERSION, and build FROM
# ruby:$RUBY_VERSION-slim again. RUBY_SOURCE_VERSION has its own name because the
# base image sets ENV RUBY_VERSION, and an ENV beats an ARG of the same name.
ARG RUBY_SOURCE_VERSION=3.4.13
ARG RUBY_SOURCE_SHA256=6474dff9c02ea685fc44877a4807a27366bf109b176dad182108bb8c96d09589
RUN set -eux; \
    savedAptMark="$(apt-mark showmanual)"; \
    apt-get update -qq; \
    apt-get install --no-install-recommends -y ca-certificates dpkg-dev g++ gcc make rustc wget xz-utils \
      libffi-dev libgmp-dev libssl-dev libyaml-dev zlib1g-dev; \
    wget -qO /tmp/ruby.tar.xz "https://cache.ruby-lang.org/pub/ruby/${RUBY_SOURCE_VERSION%.*}/ruby-${RUBY_SOURCE_VERSION}.tar.xz"; \
    echo "${RUBY_SOURCE_SHA256} */tmp/ruby.tar.xz" | sha256sum --check --strict; \
    mkdir -p /usr/src/ruby; \
    tar -xJf /tmp/ruby.tar.xz -C /usr/src/ruby --strip-components=1; \
    rm /tmp/ruby.tar.xz; \
    cd /usr/src/ruby; \
    ./configure --build="$(dpkg-architecture --query DEB_BUILD_GNU_TYPE)" --disable-install-doc --enable-shared --enable-yjit; \
    make -j"$(nproc)"; \
    make install DESTDIR=/tmp/ruby-install; \
    rm -rf /usr/local/lib/ruby /usr/local/lib/libruby* /usr/local/include/ruby-*; \
    cp -a /tmp/ruby-install/usr/local/. /usr/local/; \
    rm -rf /tmp/ruby-install; \
    cd /; \
    rm -rf /usr/src/ruby; \
    apt-mark auto '.*' > /dev/null; \
    [ -z "$savedAptMark" ] || apt-mark manual $savedAptMark > /dev/null; \
    find /usr/local -type f -executable -not -path '/usr/local/bundle/*' -exec ldd '{}' ';' 2>/dev/null \
      | awk '/=>/ { so = $(NF-1); if (index(so, "/usr/local/") == 1) { next }; gsub("^/(usr/)?", "", so); printf "*%s\n", so }' \
      | sort -u | xargs -r dpkg-query --search | cut -d: -f1 | sort -u | xargs -r apt-mark manual; \
    apt-get purge -y --auto-remove -o APT::AutoRemove::RecommendsImportant=false; \
    rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*.deb; \
    ruby -e 'abort "built #{RUBY_VERSION}, wanted #{ARGV[0]}" unless RUBY_VERSION == ARGV[0]' "$RUBY_SOURCE_VERSION"; \
    ruby --yjit -e 'abort "no YJIT" unless RubyVM::YJIT.enabled?'; \
    gem --version; bundle --version
ENV RUBY_VERSION=$RUBY_SOURCE_VERSION \
    RUBY_DOWNLOAD_URL=https://cache.ruby-lang.org/pub/ruby/3.4/ruby-$RUBY_SOURCE_VERSION.tar.xz \
    RUBY_DOWNLOAD_SHA256=$RUBY_SOURCE_SHA256


# Rails app lives here
WORKDIR /rails

# Install base packages
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y curl libjemalloc2 libvips sqlite3 && \
    ln -s /usr/lib/$(uname -m)-linux-gnu/libjemalloc.so.2 /usr/local/lib/libjemalloc.so && \
    rm -rf /var/lib/apt/lists /var/cache/apt/archives

# Set production environment variables and enable jemalloc for reduced memory usage and latency.
# Thruster gives up on an answer after 30 seconds unless told otherwise, and the agent's
# takes as long as the model does: up to the 300 seconds RubyLLM waits for one. The proxy
# in front has the same limit to raise (config/deploy.yml, response_timeout). Thruster's
# limit is on the whole answer, though, and it is Thruster that waits while a slow connection
# takes the Mac app or a long recording (the proxy keeps no copy of an answer): an hour.
# Reading a long recording as it is uploaded makes garbage of about its own size. Ruby clears
# it every 16 MB here instead of every 32, and jemalloc hands what was freed back to the
# system at once instead of keeping it: without the two, the server sat 110 MB higher after
# two 150 MB uploads and stayed there, on a machine it shares.
ENV RAILS_ENV="production" \
    BUNDLE_DEPLOYMENT="1" \
    BUNDLE_PATH="/usr/local/bundle" \
    BUNDLE_WITHOUT="development" \
    HTTP_WRITE_TIMEOUT="3600" \
    LD_PRELOAD="/usr/local/lib/libjemalloc.so" \
    MALLOC_CONF="dirty_decay_ms:0,muzzy_decay_ms:0" \
    RUBY_GC_MALLOC_LIMIT_MAX="16000000"

# Throw-away build stage to reduce size of final image
FROM base AS build

# Install packages needed to build gems, and Node for the Vite build.
# Make sure NODE_VERSION matches the Node version CI uses.
ARG NODE_VERSION=22
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y build-essential git libvips libyaml-dev pkg-config && \
    curl -fsSL https://deb.nodesource.com/setup_${NODE_VERSION}.x | bash - && \
    apt-get install --no-install-recommends -y nodejs && \
    rm -rf /var/lib/apt/lists /var/cache/apt/archives

# The final image keeps the node program alone (see there). It is set apart here, from
# wherever the package put it, so that the copy does not have to know.
RUN install -D "$(command -v node)" /opt/node/bin/node

# Install application gems
COPY vendor/* ./vendor/
COPY Gemfile Gemfile.lock ./

RUN bundle install && \
    rm -rf ~/.bundle/ "${BUNDLE_PATH}"/ruby/*/cache "${BUNDLE_PATH}"/ruby/*/bundler/gems/*/.git && \
    # -j 1 disable parallel compilation to avoid a QEMU bug: https://github.com/rails/bootsnap/issues/495
    bundle exec bootsnap precompile -j 1 --gemfile

# Install node modules. live-mix and swiss-grid are github: dependencies that
# package-lock.json records as git+ssh; both are public, so fetch them over https.
COPY package.json package-lock.json ./
RUN git config --global url."https://github.com/".insteadOf "ssh://git@github.com/" && \
    git config --global --add url."https://github.com/".insteadOf "git@github.com:" && \
    npm ci

# Copy application code
COPY . .

# Precompile bootsnap code for faster boot times.
# -j 1 disable parallel compilation to avoid a QEMU bug: https://github.com/rails/bootsnap/issues/495
RUN bundle exec bootsnap precompile -j 1 app/ lib/

# Precompiling assets for production without requiring secret RAILS_MASTER_KEY.
# vite_ruby would run npm ci again here; the layer above already did. The Vite
# build lands in public/vite, and node_modules is not needed after it.
RUN SECRET_KEY_BASE_DUMMY=1 VITE_RUBY_SKIP_ASSETS_PRECOMPILE_INSTALL=true ./bin/rails assets:precompile && \
    rm -rf node_modules


# Final stage for app image
FROM base

# Run and own only the runtime files as a non-root user for security
RUN groupadd --system --gid 1000 rails && \
    useradd rails --uid 1000 --gid 1000 --create-home --shell /bin/bash
USER 1000:1000

# Copy built artifacts: gems, application
COPY --chown=rails:rails --from=build "${BUNDLE_PATH}" "${BUNDLE_PATH}"
COPY --chown=rails:rails --from=build /rails /rails

# Node, for the one process that renders the landing page on the server: Puma starts it
# beside itself (config/puma.rb) and it runs public/vite-ssr/ssr.js, which carries all it
# needs. Only the program is brought over from the build stage, without npm. Its heap is
# kept small: it renders one page, and the machine is shared. Without Node the page still
# goes out, for the browser to render.
COPY --from=build /opt/node/bin/node /usr/local/bin/node
ENV NODE_OPTIONS="--max-old-space-size=64"

# Entrypoint prepares the database.
ENTRYPOINT ["/rails/bin/docker-entrypoint"]

# Start server via Thruster by default, this can be overwritten at runtime
EXPOSE 80
CMD ["./bin/thrust", "./bin/rails", "server"]
