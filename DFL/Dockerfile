# BUILD IMAGE
FROM deathwalker66/alpine-gcc AS builder

### [ ENV ]
ENV HTTPD_VERSION=2.4.66
ENV APR_VERSION=1.7.6
ENV APR_UTILS_VERSION=1.6.3
ENV \
    HTTPD_PREFIX=/usr/local/apache2 \
    PATH=$HTTPD_PREFIX/bin:$PATH \
    HTTPD_SOURCE=https://dlcdn.apache.org/httpd/httpd-$HTTPD_VERSION.tar.gz \
    APR_SOURCE=https://dlcdn.apache.org//apr/apr-$APR_VERSION.tar.bz2 \
    APR_UTILS_SOURCE=https://dlcdn.apache.org//apr/apr-util-$APR_UTILS_VERSION.tar.bz2 \
    RUN_DEPS=" \
              apr-dev \
              apr-util-dev \
              apr-util-ldap \
              perl \
              pcre \
              " \
    BUILD_DEPS=" \
# [NOTA]: Se cambio la base por Alpine-GCC y por lo mismo ya no es nesesario agregar los paquetes comentados:
                coreutils \
                dpkg-dev \
                dpkg \
                # gcc \
                libc-dev \
                libxml2-dev \
                lua-dev \
                # make \
                nghttp2-dev \
                openssl \
                openssl-dev \
                pcre-dev \
                tar \
                zlib-dev \
                openssl \
              "

### [ RUN ]
### [!]: Replace \ + && with ;\
RUN set -eux ;\
### Create User an Group
    adduser -u 82 -D -S -G www-data www-data ;\
    mkdir -p "$HTTPD_PREFIX" ;\
    chown www-data:www-data "$HTTPD_PREFIX" ;\
### Install Buildin Packages
    apk add --no-cache $RUN_DEPS $BUILD_DEPS ;\
### Download Sources
    mkdir /tmp/srclib /tmp/srclib/apr /tmp/srclib/apr-util ;\
    wget -O /tmp/httpd.tar.bz2 $HTTPD_SOURCE ;\
    wget -O /tmp/srclib/apr/apr.tar.bz2 $APR_SOURCE ;\
    wget -O /tmp/srclib/apr-util/aprutils.tar.bz2 $APR_UTILS_SOURCE ;\
### Unpack HTTPD
    cd /tmp ;\
    tar -xf httpd.tar.bz2 --strip-components=1 ;\
    cd /tmp/srclib/apr ;\
    tar -xf apr.tar.bz2 --strip-components=1 ;\
    cd /tmp/srclib/apr-util ;\
    tar -xf aprutils.tar.bz2 --strip-components=1 ;\
### Configure
    cd /tmp ;\
    gnuArch="$(dpkg-architecture --query DEB_BUILD_GNU_TYPE)" ;\
    ./configure \
    --build="$gnuArch" \
    --prefix="$HTTPD_PREFIX" \
    #--enable-mods-shared=reallyall \
    --enable-mods-shared="rewrite deflate headers mime negotiation setenvif dir ssl" \
    --enable-mpms-shared=all \
    --with-included-apr ;\
### MAKE !!!
    make -j "$(nproc)" ;\
    make install ;\
### STRIP BINARIES (reduce size ~30-40%)
    strip --strip-all "$HTTPD_PREFIX/bin/httpd" ;\
    find "$HTTPD_PREFIX/bin" -type f -executable -exec strip --strip-all {} \; 2>/dev/null || true ;\
    find "$HTTPD_PREFIX/modules" -type f -name "*.so" -exec strip --strip-unneeded {} \; ;\
### REMOVE UNNECESSARY FILES
    rm -rf "$HTTPD_PREFIX/man" \
           "$HTTPD_PREFIX/share/man" \
           "$HTTPD_PREFIX/include" \
           "$HTTPD_PREFIX/build" ;\
    find "$HTTPD_PREFIX" -name "*.a" -delete ;\
    find "$HTTPD_PREFIX" -name "*.la" -delete ;\
### Configure Logs
    sed -ri \
    -e 's!^(\s*CustomLog)\s+\S+!\1 /proc/self/fd/1!g' \
    -e 's!^(\s*ErrorLog)\s+\S+!\1 /proc/self/fd/2!g' \
    -e 's!^(\s*TransferLog)\s+\S+!\1 /proc/self/fd/1!g' \
    "$HTTPD_PREFIX/conf/httpd.conf" \
    "$HTTPD_PREFIX/conf/extra/httpd-ssl.conf" ;\
### Create Certificades for HTTPS
    openssl req -new -x509 -nodes -days 1000 -newkey rsa:2048 -keyout $HTTPD_PREFIX/conf/server.key -out $HTTPD_PREFIX/conf/server.crt \
    -subj "/C=GT/ST=Guatemala/L=Guatemala/O=CatWare Dev Division" ;\
### Clean build dependencies
    apk del $BUILD_DEPS ;\
    rm -rf /var/cache/apk/* /tmp/* ;\
### Create necessary files for final image
    mkdir -p /etc ;\
    touch /etc/group /etc/passwd ;\
    cat /etc/group > /tmp/group ;\
    cat /etc/passwd > /tmp/passwd

# FINAL IMAGE 
FROM deathwalker66/alpine 

LABEL Maintainer="CatDEV <dev.catnet@gmail.com>"

### [ ENV ]
ENV HTTPD_PREFIX=/usr/local/apache2 \
    PATH=/usr/local/apache2/bin:$PATH

### COPY
COPY ./PRC/profile /etc/profile
COPY SCP /SCP
COPY --from=builder /usr/local/apache2 /usr/local/apache2
COPY --from=builder /tmp/passwd /etc/passwd
COPY --from=builder /tmp/group /etc/group

### [ RUN ]
### [!]: Replace \ + && with ;\
RUN set -eux ;\
### Install Runtime Packages
    apk add --no-cache \
        apr \
        apr-util \
        apr-util-ldap \
        pcre \
        openssl ;\
### Verify Apache
    /usr/local/apache2/bin/httpd -v ;\
### Create Directories
    mkdir -p /APP /COM /var/log/apache2 ;\
    chown -R www-data:www-data /APP /COM /usr/local/apache2/logs ;\
### Set Script Permissions
    chmod +x /SCP/* ;\
### Fix permissions
    chmod 777 /APP /COM 

### [ EXPOSE ]
EXPOSE 22 80 443 8000 9001 9002 9003 9004 9005 9006 9007 9008 9009 9010

### [ VOLUME ]
VOLUME ["/APP", "/COM", "/usr/local/apache2/logs"]

### [ ENTRYPOINT ]
ENTRYPOINT ["/usr/bin/dumb-init", "--"]

### [ CMD ]
CMD ["/SCP/entrypoint.sh"]