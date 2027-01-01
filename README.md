# custom papers

## 初期化

```sh
./scripts/init.sh
```

## ビルド

```sh
docker-compose run --rm app bash
```

### ソースコードをダウンロード

(Docker 内部で実行)
```sh
./scripts/01_download_source.sh
```

### バージョン管理

(Docker 内部で実行)
```sh
./scripts/02_quilt_add.sh
```

### ソースコード修正

1. `document_view/actions.rs`
   * ```sh
     vi shell/src/document_view/actions.rs
     ```
   * 以下のメソッドを探す(L35 辺り)
     ```rust
     pub(crate) fn set_action_state(&self, name: &str, state: &glib::Variant) {
         self.document_action_group.change_action_state(name, state)
     }
     ```
   * この直後に次のメソッドを追加
     ```rust
     pub(crate) fn toggle_rtl(&self) {
         if let Some(state) = self.document_action_group.action_state("rtl") {
             let rtl = state.get::<bool>().unwrap();
             self.document_action_group
                 .change_action_state("rtl", &(!rtl).into());
         }
     }
     ```
2. `window.rs`
    * ```sh
      vi shell/src/window.rs
      ```
    * `gio::ActionEntryBuilder::new` がある `actions` 配列を探し(L367 辺り)、その配列の末尾に以下を追加
      ```rust
      gio::ActionEntryBuilder::new("rtl")
          .activate(glib::clone!(
              #[weak(rename_to = obj)]
              self,
              move |_, _, _| {
                  obj.document_view.toggle_rtl();
              }
          ))
          .build(),
      ```
3. `application.rs`
    * ```sh
      vi shell/src/application.rs
      ```
    * 以下の行を探す(L381 辺り)
      ```rust
      obj.set_accels_for_action("win.presentation", &["F5", "<Shift>F5"]);
      ```
    * その直後に以下1行を追加
      ```rust
      obj.set_accels_for_action("win.rtl", &["<Ctrl><Alt>R"]);
      ```
4. `document_view.rs`
   * ```sh
     vi shell/src/document_view.rs
     ```
   * `impl PpsDocumentView {` を探し(L869 辺り)、その直後に以下を追加
     ```rust
     pub(crate) fn toggle_rtl(&self) {
         self.imp().toggle_rtl();
     }
     ```
5. `libview/pps-view-private.h`
   * ```sh
     vi libview/pps-view-private.h
     ```
   * `gboolean pending_scroll_animation;` を探し(L115 辺り)、その直後に以下を追加
     ```h
     gdouble page_nav_scroll_accum;
     ```
6. `libview/pps-view.blp`
   * ```sh
     vi libview/pps-view.blp
     ```
   * `EventControllerScroll` を探し(L24 辺り)、 `flags: vertical;` の行の直下に以下を追加
     ```blp
     propagation-phase: capture;
     ```
7. `libview/pps-view.c`
   * ```sh
     vi libview/pps-view.c
     ```
   * `state = gtk_event_controller_get_current_event_state (GTK_EVENT_CONTROLLER (self)) & gtk_accelerator_get_default_mod_mask ();` を探し(L3539 辺り)、 `if (state == GDK_CONTROL_MASK) {
` から始まる if 文の終了する行の直下に以下を追加
     ```c
	 if (!pps_document_model_get_continuous (priv->model) &&
	     pps_view_page_fits (view, GTK_ORIENTATION_VERTICAL)) {
	 	gdouble delta = dy != 0 ? dy : dx;

	 	if (delta == 0)
	 		return FALSE;

	 	if (gtk_event_controller_scroll_get_unit (self) == GDK_SCROLL_UNIT_SURFACE) {
	 		/* Accumulate smooth-scroll deltas (touchpads) so a
	 		 * single gesture does not skip multiple pages. */
	 		priv->page_nav_scroll_accum += delta;
	 		if (priv->page_nav_scroll_accum >= 1.0) {
	 			pps_view_next_page (view);
	 			priv->page_nav_scroll_accum = 0;
	 		} else if (priv->page_nav_scroll_accum <= -1.0) {
	 			pps_view_previous_page (view);
	 			priv->page_nav_scroll_accum = 0;
	 		}
	 	} else {
	 		priv->page_nav_scroll_accum = 0;
	 		if (delta > 0)
	 			pps_view_next_page (view);
	 		else
	 			pps_view_previous_page (view);
	 	}
	 	return TRUE;
	 }
     ```

### 変更の適用

(Docker 内部で実行)
```sh
./scripts/03_apply_change.sh
```

### ビルド

(Docker 内部で実行)
```sh
./scripts/04_build.sh
```

## インストール

```sh
sudo apt install -y \
    ./papers_50.2-0ubuntu0.1+rtl1_amd64.deb \
    ./papers-common_50.2-0ubuntu0.1+rtl1_all.deb \
    ./libppsdocument-4.0-6_50.2-0ubuntu0.1+rtl1_amd64.deb \
    ./libppsview-4.0-5_50.2-0ubuntu0.1+rtl1_amd64.deb
```

## 参考
https://gitlab.gnome.org/GNOME/papers/-/merge_requests/767/diffs
