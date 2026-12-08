#ifndef FLUXORA_APPLICATION_ICON_H_
#define FLUXORA_APPLICATION_ICON_H_

#include <flutter_linux/flutter_linux.h>
#include <gtk/gtk.h>
#include <glib/gstdio.h>
#include <stdlib.h>
#include <string.h>

// Only inspect the observed executable's matching desktop file. Do not enumerate
// installed apps, execute an Exec command, or infer identity from a display name.
static gchar* application_icon_name(const gchar* process) {
  g_autofree gchar* executable = realpath(process, nullptr);
  if (executable == nullptr) return nullptr;
  g_autofree gchar* basename = g_path_get_basename(process);
  g_autofree gchar* desktop_name = g_strconcat(basename, ".desktop", nullptr);
  const gchar* const* system_dirs = g_get_system_data_dirs();
  for (int i = -1; i < (int)g_strv_length((gchar**)system_dirs); ++i) {
    const gchar* directory = i < 0 ? g_get_user_data_dir() : system_dirs[i];
    g_autofree gchar* filename = g_build_filename(directory, "applications", desktop_name, nullptr);
    GStatBuf stat_buffer;
    if (g_stat(filename, &stat_buffer) != 0 || stat_buffer.st_size > 64 * 1024) continue;
    g_autoptr(GKeyFile) file = g_key_file_new();
    if (!g_key_file_load_from_file(file, filename, G_KEY_FILE_NONE, nullptr)) continue;
    if (g_key_file_get_boolean(file, "Desktop Entry", "Hidden", nullptr)) continue;
    g_autofree gchar* command = g_key_file_get_string(file, "Desktop Entry", "Exec", nullptr);
    gint argc = 0;
    g_auto(GStrv) argv = nullptr;
    if (command == nullptr || !g_shell_parse_argv(command, &argc, &argv, nullptr) || argc == 0) continue;
    g_autofree gchar* target = g_path_is_absolute(argv[0])
        ? g_strdup(argv[0]) : g_find_program_in_path(argv[0]);
    g_autofree gchar* canonical = target == nullptr ? nullptr : realpath(target, nullptr);
    if (canonical == nullptr || g_strcmp0(executable, canonical) != 0) continue;
    gchar* icon = g_key_file_get_string(file, "Desktop Entry", "Icon", nullptr);
    if (icon != nullptr && icon[0] != '\0' &&
        (g_path_is_absolute(icon) || strchr(icon, '/') == nullptr)) return icon;
    g_free(icon);
  }
  return nullptr;
}

static void application_icon_reply(FlMethodCall* call, GdkPixbuf* image) {
  gchar* buffer = nullptr;
  gsize size = 0;
  if (image != nullptr) {
    gdk_pixbuf_save_to_buffer(image, &buffer, &size, "png", nullptr, nullptr);
  }
  g_autoptr(FlValue) value = buffer == nullptr || size > 1024 * 1024
      ? fl_value_new_null()
      : fl_value_new_uint8_list(reinterpret_cast<const uint8_t*>(buffer), size);
  fl_method_call_respond_success(call, value, nullptr);
  g_free(buffer);
  g_object_unref(call);
}

static void application_icon_loaded(GObject* source, GAsyncResult* result, gpointer data) {
  g_autoptr(GdkPixbuf) image = gtk_icon_info_load_icon_finish(GTK_ICON_INFO(source), result, nullptr);
  application_icon_reply(FL_METHOD_CALL(data), image);
}

static void application_icon_resolved(GObject*, GAsyncResult* result, gpointer data) {
  FlMethodCall* call = FL_METHOD_CALL(data);
  g_autofree gchar* name = static_cast<gchar*>(g_task_propagate_pointer(G_TASK(result), nullptr));
  if (name == nullptr) {
    application_icon_reply(call, nullptr);
    return;
  }
  g_autoptr(GIcon) icon = nullptr;
  if (g_path_is_absolute(name)) {
    g_autoptr(GFile) file = g_file_new_for_path(name);
    icon = G_ICON(g_file_icon_new(file));
  } else {
    icon = G_ICON(g_themed_icon_new(name));
  }
  GtkIconInfo* info = gtk_icon_theme_lookup_by_gicon(
      gtk_icon_theme_get_default(), icon, 96, GTK_ICON_LOOKUP_FORCE_SIZE);
  if (info == nullptr) {
    application_icon_reply(call, nullptr);
    return;
  }
  gtk_icon_info_load_icon_async(info, nullptr, application_icon_loaded, call);
  g_object_unref(info);
}

static void register_application_icon(FlBinaryMessenger* messenger) {
  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  g_autoptr(FlMethodChannel) channel = fl_method_channel_new(
      messenger, "fluxora/application_icon", FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(channel,
      [](FlMethodChannel*, FlMethodCall* call, gpointer) {
        if (g_strcmp0(fl_method_call_get_name(call), "read") != 0) {
          fl_method_call_respond_not_implemented(call, nullptr);
          return;
        }
        FlValue* args = fl_method_call_get_args(call);
        FlValue* value = args != nullptr && fl_value_get_type(args) == FL_VALUE_TYPE_MAP
            ? fl_value_lookup_string(args, "path") : nullptr;
        const gchar* path = value != nullptr && fl_value_get_type(value) == FL_VALUE_TYPE_STRING
            ? fl_value_get_string(value) : nullptr;
        if (path == nullptr || !g_path_is_absolute(path) || strlen(path) > 4096) {
          fl_method_call_respond_success(call, nullptr, nullptr);
          return;
        }
        GTask* task = g_task_new(nullptr, nullptr, application_icon_resolved, g_object_ref(call));
        g_task_set_task_data(task, g_strdup(path), g_free);
        g_task_run_in_thread(task, [](GTask* task, gpointer, gpointer path, GCancellable*) {
          g_task_return_pointer(task, application_icon_name(static_cast<const gchar*>(path)), g_free);
        });
        g_object_unref(task);
      }, nullptr, nullptr);
}

#endif
