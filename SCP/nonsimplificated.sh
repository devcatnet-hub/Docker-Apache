#!/bin/bash

/usr/sbin/sshd -D &
/usr/local/apache2/bin/httpd -D FOREGROUND
