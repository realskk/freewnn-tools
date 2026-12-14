# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2026 realskk
CC = cc
CFLAGS = -O2 -std=c11 -Wall -Wextra
CPPFLAGS = -D_POSIX_C_SOURCE=200809L -I/usr/local/include
LDFLAGS = -L/usr/local/lib
PLATFORM_LIBS != case "$$(uname -s)" in FreeBSD) printf '%s' '-liconv -lcrypt';; *) printf '%s' '-lcrypt';; esac
LDLIBS = -lwnn ${PLATFORM_LIBS}
BUILD_DIR = build
PREFIX = /usr/local
DESTDIR =

PROGRAMS = ${BUILD_DIR}/wnn-dic-search ${BUILD_DIR}/wnn-dic-add ${BUILD_DIR}/wnn-dic-delete ${BUILD_DIR}/wnn-dic-save

all: ${PROGRAMS}

${BUILD_DIR}/wnn-dic-search: wnn-dic-search.c wnn-client.c wnn-client.h
	mkdir -p "${BUILD_DIR}"
	${CC} ${CPPFLAGS} ${CFLAGS} wnn-dic-search.c wnn-client.c ${LDFLAGS} ${LDLIBS} -o "$@"

${BUILD_DIR}/wnn-dic-add: wnn-dic-add.c wnn-client.c wnn-client.h
	mkdir -p "${BUILD_DIR}"
	${CC} ${CPPFLAGS} ${CFLAGS} wnn-dic-add.c wnn-client.c ${LDFLAGS} ${LDLIBS} -o "$@"

${BUILD_DIR}/wnn-dic-delete: wnn-dic-delete.c wnn-client.c wnn-client.h
	mkdir -p "${BUILD_DIR}"
	${CC} ${CPPFLAGS} ${CFLAGS} wnn-dic-delete.c wnn-client.c ${LDFLAGS} ${LDLIBS} -o "$@"

${BUILD_DIR}/wnn-dic-save: wnn-dic-save.c wnn-client.c wnn-client.h
	mkdir -p "${BUILD_DIR}"
	${CC} ${CPPFLAGS} ${CFLAGS} wnn-dic-save.c wnn-client.c ${LDFLAGS} ${LDLIBS} -o "$@"

check: all
	sh tests/cli.sh "${BUILD_DIR}"

install: all
	install -d "${DESTDIR}${PREFIX}/bin"
	install -m 755 ${PROGRAMS} "${DESTDIR}${PREFIX}/bin/"

.PHONY: all check install
