#ifndef FLUXORA_QUICK_CONTROL_WINDOW_H_
#define FLUXORA_QUICK_CONTROL_WINDOW_H_

#include <flutter_linux/flutter_linux.h>
#include <gtk/gtk.h>
#include <string.h>

// Owned by MyApplication. The main view owns the engine and all plugins.
struct QuickControlWindow {
  GtkWindow* main;
  FlEngine* engine;
  FlMethodChannel* channel;
  GtkWidget* panel;

  void attach(GtkWindow* window, FlEngine* shared_engine) {
    main = window;
    engine = shared_engine;
    g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
    channel = fl_method_channel_new(fl_engine_get_binary_messenger(engine),
                                    "fluxora/quick_control_window",
                                    FL_METHOD_CODEC(codec));
    fl_method_channel_set_method_call_handler(channel, on_method, this,
                                              nullptr);
    g_signal_connect(main, "window-state-event", G_CALLBACK(on_state), this);
  }

  void detach() {
    if (!channel) return;
    g_signal_handlers_disconnect_by_data(main, this);
    fl_method_channel_set_method_call_handler(channel, nullptr, nullptr,
                                              nullptr);
    if (panel) gtk_widget_destroy(panel);
    g_clear_object(&channel);
    main = nullptr;
    engine = nullptr;
  }

  static void on_method(FlMethodChannel*, FlMethodCall* call, gpointer data) {
    auto* self = static_cast<QuickControlWindow*>(data);
    const gchar* method = fl_method_call_get_name(call);
    g_autoptr(FlValue) result = nullptr;
    if (g_str_equal(method, "show")) {
      // Linux has the engine directly. GTK draws the native frame and Dart
      // applies the corner radius to the panel content.
      const int64_t id = self->show();
      if (id < 0) {
        fl_method_call_respond_error(
            call, "no_view", "Failed to add Flutter view", nullptr, nullptr);
        return;
      }
      result = fl_value_new_int(id);
    } else if (g_str_equal(method, "hide")) {
      if (self->panel && gtk_widget_get_visible(self->panel)) {
        gtk_widget_hide(self->panel);
        self->sync_lifecycle();
      }
      result = fl_value_new_bool(TRUE);
    } else {
      fl_method_call_respond_not_implemented(call, nullptr);
      return;
    }
    fl_method_call_respond_success(call, result, nullptr);
  }

  static gboolean on_close(GtkWidget* window, GdkEvent*, gpointer data) {
    auto* self = static_cast<QuickControlWindow*>(data);
    FlView* view = FL_VIEW(gtk_bin_get_child(GTK_BIN(window)));
    g_autoptr(FlValue) id = fl_value_new_int(fl_view_get_id(view));
    fl_method_channel_invoke_method(self->channel, "close", id, nullptr,
                                    nullptr, nullptr);
    return TRUE;  // Dart serializes close with show and calls hide.
  }

  int64_t show() {
    if (!panel) {
      // An independent toplevel stays usable when the main window is minimized.
      panel = gtk_window_new(GTK_WINDOW_TOPLEVEL);
      gtk_window_set_title(GTK_WINDOW(panel), "Fluxora");
      gtk_window_set_type_hint(GTK_WINDOW(panel), GDK_WINDOW_TYPE_HINT_UTILITY);
      gtk_window_set_skip_taskbar_hint(GTK_WINDOW(panel), TRUE);
      gtk_window_set_resizable(GTK_WINDOW(panel), FALSE);
      gtk_window_set_position(GTK_WINDOW(panel), GTK_WIN_POS_MOUSE);
      g_signal_connect(panel, "destroy", G_CALLBACK(gtk_widget_destroyed),
                       &panel);
      g_signal_connect(panel, "delete-event", G_CALLBACK(on_close), this);
      g_signal_connect(panel, "window-state-event", G_CALLBACK(on_state), this);

      FlView* view = fl_view_new_for_engine(engine);
      const GdkRGBA transparent = {0, 0, 0, 0};
      fl_view_set_background_color(view, &transparent);
      gtk_container_add(GTK_CONTAINER(panel), GTK_WIDGET(view));
      if (fl_view_get_id(view) < 0) {
        gtk_widget_destroy(panel);
        return -1;
      }
    }
    GtkWidget* view = gtk_bin_get_child(GTK_BIN(panel));
    if (!gtk_widget_get_visible(panel)) {
      GdkDisplay* display = gtk_widget_get_display(panel);
      GdkSeat* seat = gdk_display_get_default_seat(display);
      GdkDevice* pointer = seat ? gdk_seat_get_pointer(seat) : nullptr;
      GdkMonitor* monitor = gdk_display_get_primary_monitor(display);
      if (pointer) {
        gint x, y;
        gdk_device_get_position(pointer, nullptr, &x, &y);
        monitor = gdk_display_get_monitor_at_point(display, x, y);
      }
      // GTK reports logical pixels. Leave room for the native title and frame.
      gint width = 400;
      gint height = 660;
      if (monitor) {
        GdkRectangle area;
        gdk_monitor_get_workarea(monitor, &area);
        width = CLAMP(area.width - 16, 1, width);
        height = CLAMP(area.height - 64, 1, height);
      }
      gtk_widget_set_size_request(view, width, height);
      gtk_widget_show_all(panel);
    }
    gtk_window_present(GTK_WINDOW(panel));
    gtk_widget_grab_focus(view);
    sync_lifecycle();
    return fl_view_get_id(FL_VIEW(view));
  }

  // Flutter Linux observes only the implicit view. A hidden main window would
  // otherwise suspend rendering in the visible secondary view as well.
  static gboolean on_state(GtkWidget*, GdkEventWindowState*, gpointer data) {
    auto* self = static_cast<QuickControlWindow*>(data);
    if (self->panel && gtk_widget_get_visible(self->panel)) {
      self->sync_lifecycle();
    }
    return FALSE;
  }

  void sync_lifecycle() {
    GtkWidget* windows[] = {GTK_WIDGET(main), panel};
    const char* state = "AppLifecycleState.hidden";
    for (GtkWidget* widget : windows) {
      GdkWindow* window = gtk_widget_get_window(widget);
      if (!window || !gtk_widget_get_visible(widget)) continue;
      const auto flags = gdk_window_get_state(window);
      if (flags & (GDK_WINDOW_STATE_ICONIFIED | GDK_WINDOW_STATE_WITHDRAWN)) {
        continue;
      }
      if (flags & GDK_WINDOW_STATE_FOCUSED) {
        state = "AppLifecycleState.resumed";
        break;
      }
      state = "AppLifecycleState.inactive";
    }
    g_autoptr(GBytes) message = g_bytes_new_static(state, strlen(state));
    fl_binary_messenger_send_on_channel(fl_engine_get_binary_messenger(engine),
                                        "flutter/lifecycle", message, nullptr,
                                        nullptr, nullptr);
  }
};

#endif  // FLUXORA_QUICK_CONTROL_WINDOW_H_
