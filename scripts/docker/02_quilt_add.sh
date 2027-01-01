#!/bin/bash

cd /app/work/papers-50.2
quilt new rtl-shortcut.patch
quilt add shell/src/document_view/actions.rs
quilt add shell/src/window.rs
quilt add shell/src/application.rs
quilt add shell/src/document_view.rs
quilt add libview/pps-view-private.h
quilt add libview/pps-view.blp
quilt add libview/pps-view.c
