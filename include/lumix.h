// Ghostty embedding API. The documentation for the embedding API is
// only within the Zig source files that define the implementations. This
// isn't meant to be a general purpose embedding API (yet) so there hasn't
// been documentation or example work beyond that.
//
// The only consumer of this API is the macOS app, but the API is built to
// be more general purpose.
#ifndef LUMIX_H
#define LUMIX_H

#ifdef __cplusplus
extern "C" {
#endif

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <sys/types.h>

//-------------------------------------------------------------------
// Macros

#define LUMIX_SUCCESS 0

//-------------------------------------------------------------------
// Types

// Opaque types
typedef void* lumix_app_t;
typedef void* lumix_config_t;
typedef void* lumix_surface_t;
typedef void* lumix_inspector_t;

// All the types below are fully defined and must be kept in sync with
// their Zig counterparts. Any changes to these types MUST have an associated
// Zig change.
typedef enum {
  LUMIX_PLATFORM_INVALID,
  LUMIX_PLATFORM_MACOS,
  LUMIX_PLATFORM_IOS,
} lumix_platform_e;

typedef enum {
  LUMIX_CLIPBOARD_STANDARD,
  LUMIX_CLIPBOARD_SELECTION,
} lumix_clipboard_e;

typedef enum {
  LUMIX_CLIPBOARD_REQUEST_PASTE,
  LUMIX_CLIPBOARD_REQUEST_OSC_52_READ,
  LUMIX_CLIPBOARD_REQUEST_OSC_52_WRITE,
} lumix_clipboard_request_e;

typedef enum {
  LUMIX_MOUSE_RELEASE,
  LUMIX_MOUSE_PRESS,
} lumix_input_mouse_state_e;

typedef enum {
  LUMIX_MOUSE_UNKNOWN,
  LUMIX_MOUSE_LEFT,
  LUMIX_MOUSE_RIGHT,
  LUMIX_MOUSE_MIDDLE,
} lumix_input_mouse_button_e;

typedef enum {
  LUMIX_MOUSE_MOMENTUM_NONE,
  LUMIX_MOUSE_MOMENTUM_BEGAN,
  LUMIX_MOUSE_MOMENTUM_STATIONARY,
  LUMIX_MOUSE_MOMENTUM_CHANGED,
  LUMIX_MOUSE_MOMENTUM_ENDED,
  LUMIX_MOUSE_MOMENTUM_CANCELLED,
  LUMIX_MOUSE_MOMENTUM_MAY_BEGIN,
} lumix_input_mouse_momentum_e;

typedef enum {
  LUMIX_COLOR_SCHEME_LIGHT = 0,
  LUMIX_COLOR_SCHEME_DARK = 1,
} lumix_color_scheme_e;

// This is a packed struct (see src/input/mouse.zig) but the C standard
// afaik doesn't let us reliably define packed structs so we build it up
// from scratch.
typedef int lumix_input_scroll_mods_t;

typedef enum {
  LUMIX_MODS_NONE = 0,
  LUMIX_MODS_SHIFT = 1 << 0,
  LUMIX_MODS_CTRL = 1 << 1,
  LUMIX_MODS_ALT = 1 << 2,
  LUMIX_MODS_SUPER = 1 << 3,
  LUMIX_MODS_CAPS = 1 << 4,
  LUMIX_MODS_NUM = 1 << 5,
  LUMIX_MODS_SHIFT_RIGHT = 1 << 6,
  LUMIX_MODS_CTRL_RIGHT = 1 << 7,
  LUMIX_MODS_ALT_RIGHT = 1 << 8,
  LUMIX_MODS_SUPER_RIGHT = 1 << 9,
} lumix_input_mods_e;

typedef enum {
  LUMIX_ACTION_RELEASE,
  LUMIX_ACTION_PRESS,
  LUMIX_ACTION_REPEAT,
} lumix_input_action_e;

// Based on: https://www.w3.org/TR/uievents-code/
typedef enum {
  LUMIX_KEY_UNIDENTIFIED,

  // "Writing System Keys" § 3.1.1
  LUMIX_KEY_BACKQUOTE,
  LUMIX_KEY_BACKSLASH,
  LUMIX_KEY_BRACKET_LEFT,
  LUMIX_KEY_BRACKET_RIGHT,
  LUMIX_KEY_COMMA,
  LUMIX_KEY_DIGIT_0,
  LUMIX_KEY_DIGIT_1,
  LUMIX_KEY_DIGIT_2,
  LUMIX_KEY_DIGIT_3,
  LUMIX_KEY_DIGIT_4,
  LUMIX_KEY_DIGIT_5,
  LUMIX_KEY_DIGIT_6,
  LUMIX_KEY_DIGIT_7,
  LUMIX_KEY_DIGIT_8,
  LUMIX_KEY_DIGIT_9,
  LUMIX_KEY_EQUAL,
  LUMIX_KEY_INTL_BACKSLASH,
  LUMIX_KEY_INTL_RO,
  LUMIX_KEY_INTL_YEN,
  LUMIX_KEY_A,
  LUMIX_KEY_B,
  LUMIX_KEY_C,
  LUMIX_KEY_D,
  LUMIX_KEY_E,
  LUMIX_KEY_F,
  LUMIX_KEY_G,
  LUMIX_KEY_H,
  LUMIX_KEY_I,
  LUMIX_KEY_J,
  LUMIX_KEY_K,
  LUMIX_KEY_L,
  LUMIX_KEY_M,
  LUMIX_KEY_N,
  LUMIX_KEY_O,
  LUMIX_KEY_P,
  LUMIX_KEY_Q,
  LUMIX_KEY_R,
  LUMIX_KEY_S,
  LUMIX_KEY_T,
  LUMIX_KEY_U,
  LUMIX_KEY_V,
  LUMIX_KEY_W,
  LUMIX_KEY_X,
  LUMIX_KEY_Y,
  LUMIX_KEY_Z,
  LUMIX_KEY_MINUS,
  LUMIX_KEY_PERIOD,
  LUMIX_KEY_QUOTE,
  LUMIX_KEY_SEMICOLON,
  LUMIX_KEY_SLASH,

  // "Functional Keys" § 3.1.2
  LUMIX_KEY_ALT_LEFT,
  LUMIX_KEY_ALT_RIGHT,
  LUMIX_KEY_BACKSPACE,
  LUMIX_KEY_CAPS_LOCK,
  LUMIX_KEY_CONTEXT_MENU,
  LUMIX_KEY_CONTROL_LEFT,
  LUMIX_KEY_CONTROL_RIGHT,
  LUMIX_KEY_ENTER,
  LUMIX_KEY_META_LEFT,
  LUMIX_KEY_META_RIGHT,
  LUMIX_KEY_SHIFT_LEFT,
  LUMIX_KEY_SHIFT_RIGHT,
  LUMIX_KEY_SPACE,
  LUMIX_KEY_TAB,
  LUMIX_KEY_CONVERT,
  LUMIX_KEY_KANA_MODE,
  LUMIX_KEY_NON_CONVERT,

  // "Control Pad Section" § 3.2
  LUMIX_KEY_DELETE,
  LUMIX_KEY_END,
  LUMIX_KEY_HELP,
  LUMIX_KEY_HOME,
  LUMIX_KEY_INSERT,
  LUMIX_KEY_PAGE_DOWN,
  LUMIX_KEY_PAGE_UP,

  // "Arrow Pad Section" § 3.3
  LUMIX_KEY_ARROW_DOWN,
  LUMIX_KEY_ARROW_LEFT,
  LUMIX_KEY_ARROW_RIGHT,
  LUMIX_KEY_ARROW_UP,

  // "Numpad Section" § 3.4
  LUMIX_KEY_NUM_LOCK,
  LUMIX_KEY_NUMPAD_0,
  LUMIX_KEY_NUMPAD_1,
  LUMIX_KEY_NUMPAD_2,
  LUMIX_KEY_NUMPAD_3,
  LUMIX_KEY_NUMPAD_4,
  LUMIX_KEY_NUMPAD_5,
  LUMIX_KEY_NUMPAD_6,
  LUMIX_KEY_NUMPAD_7,
  LUMIX_KEY_NUMPAD_8,
  LUMIX_KEY_NUMPAD_9,
  LUMIX_KEY_NUMPAD_ADD,
  LUMIX_KEY_NUMPAD_BACKSPACE,
  LUMIX_KEY_NUMPAD_CLEAR,
  LUMIX_KEY_NUMPAD_CLEAR_ENTRY,
  LUMIX_KEY_NUMPAD_COMMA,
  LUMIX_KEY_NUMPAD_DECIMAL,
  LUMIX_KEY_NUMPAD_DIVIDE,
  LUMIX_KEY_NUMPAD_ENTER,
  LUMIX_KEY_NUMPAD_EQUAL,
  LUMIX_KEY_NUMPAD_MEMORY_ADD,
  LUMIX_KEY_NUMPAD_MEMORY_CLEAR,
  LUMIX_KEY_NUMPAD_MEMORY_RECALL,
  LUMIX_KEY_NUMPAD_MEMORY_STORE,
  LUMIX_KEY_NUMPAD_MEMORY_SUBTRACT,
  LUMIX_KEY_NUMPAD_MULTIPLY,
  LUMIX_KEY_NUMPAD_PAREN_LEFT,
  LUMIX_KEY_NUMPAD_PAREN_RIGHT,
  LUMIX_KEY_NUMPAD_SUBTRACT,
  LUMIX_KEY_NUMPAD_SEPARATOR,
  LUMIX_KEY_NUMPAD_UP,
  LUMIX_KEY_NUMPAD_DOWN,
  LUMIX_KEY_NUMPAD_RIGHT,
  LUMIX_KEY_NUMPAD_LEFT,
  LUMIX_KEY_NUMPAD_BEGIN,
  LUMIX_KEY_NUMPAD_HOME,
  LUMIX_KEY_NUMPAD_END,
  LUMIX_KEY_NUMPAD_INSERT,
  LUMIX_KEY_NUMPAD_DELETE,
  LUMIX_KEY_NUMPAD_PAGE_UP,
  LUMIX_KEY_NUMPAD_PAGE_DOWN,

  // "Function Section" § 3.5
  LUMIX_KEY_ESCAPE,
  LUMIX_KEY_F1,
  LUMIX_KEY_F2,
  LUMIX_KEY_F3,
  LUMIX_KEY_F4,
  LUMIX_KEY_F5,
  LUMIX_KEY_F6,
  LUMIX_KEY_F7,
  LUMIX_KEY_F8,
  LUMIX_KEY_F9,
  LUMIX_KEY_F10,
  LUMIX_KEY_F11,
  LUMIX_KEY_F12,
  LUMIX_KEY_F13,
  LUMIX_KEY_F14,
  LUMIX_KEY_F15,
  LUMIX_KEY_F16,
  LUMIX_KEY_F17,
  LUMIX_KEY_F18,
  LUMIX_KEY_F19,
  LUMIX_KEY_F20,
  LUMIX_KEY_F21,
  LUMIX_KEY_F22,
  LUMIX_KEY_F23,
  LUMIX_KEY_F24,
  LUMIX_KEY_F25,
  LUMIX_KEY_FN,
  LUMIX_KEY_FN_LOCK,
  LUMIX_KEY_PRINT_SCREEN,
  LUMIX_KEY_SCROLL_LOCK,
  LUMIX_KEY_PAUSE,

  // "Media Keys" § 3.6
  LUMIX_KEY_BROWSER_BACK,
  LUMIX_KEY_BROWSER_FAVORITES,
  LUMIX_KEY_BROWSER_FORWARD,
  LUMIX_KEY_BROWSER_HOME,
  LUMIX_KEY_BROWSER_REFRESH,
  LUMIX_KEY_BROWSER_SEARCH,
  LUMIX_KEY_BROWSER_STOP,
  LUMIX_KEY_EJECT,
  LUMIX_KEY_LAUNCH_APP_1,
  LUMIX_KEY_LAUNCH_APP_2,
  LUMIX_KEY_LAUNCH_MAIL,
  LUMIX_KEY_MEDIA_PLAY_PAUSE,
  LUMIX_KEY_MEDIA_SELECT,
  LUMIX_KEY_MEDIA_STOP,
  LUMIX_KEY_MEDIA_TRACK_NEXT,
  LUMIX_KEY_MEDIA_TRACK_PREVIOUS,
  LUMIX_KEY_POWER,
  LUMIX_KEY_SLEEP,
  LUMIX_KEY_AUDIO_VOLUME_DOWN,
  LUMIX_KEY_AUDIO_VOLUME_MUTE,
  LUMIX_KEY_AUDIO_VOLUME_UP,
  LUMIX_KEY_WAKE_UP,

  // "Legacy, Non-standard, and Special Keys" § 3.7
  LUMIX_KEY_COPY,
  LUMIX_KEY_CUT,
  LUMIX_KEY_PASTE,
} lumix_input_key_e;

typedef struct {
  lumix_input_action_e action;
  lumix_input_mods_e mods;
  lumix_input_mods_e consumed_mods;
  uint32_t keycode;
  const char* text;
  uint32_t unshifted_codepoint;
  bool composing;
} lumix_input_key_s;

typedef enum {
  LUMIX_TRIGGER_PHYSICAL,
  LUMIX_TRIGGER_UNICODE,
} lumix_input_trigger_tag_e;

typedef union {
  lumix_input_key_e translated;
  lumix_input_key_e physical;
  uint32_t unicode;
} lumix_input_trigger_key_u;

typedef struct {
  lumix_input_trigger_tag_e tag;
  lumix_input_trigger_key_u key;
  lumix_input_mods_e mods;
} lumix_input_trigger_s;

typedef struct {
  const char* action_key;
  const char* action;
  const char* title;
  const char* description;
} lumix_command_s;

typedef enum {
  LUMIX_BUILD_MODE_DEBUG,
  LUMIX_BUILD_MODE_RELEASE_SAFE,
  LUMIX_BUILD_MODE_RELEASE_FAST,
  LUMIX_BUILD_MODE_RELEASE_SMALL,
} lumix_build_mode_e;

typedef struct {
  lumix_build_mode_e build_mode;
  const char* version;
  uintptr_t version_len;
} lumix_info_s;

typedef struct {
  const char* message;
} lumix_diagnostic_s;

typedef struct {
  const char* ptr;
  uintptr_t len;
} lumix_string_s;

typedef struct {
  double tl_px_x;
  double tl_px_y;
  uint32_t offset_start;
  uint32_t offset_len;
  const char* text;
  uintptr_t text_len;
} lumix_text_s;

typedef enum {
  LUMIX_POINT_ACTIVE,
  LUMIX_POINT_VIEWPORT,
  LUMIX_POINT_SCREEN,
  LUMIX_POINT_SURFACE,
} lumix_point_tag_e;

typedef enum {
  LUMIX_POINT_COORD_EXACT,
  LUMIX_POINT_COORD_TOP_LEFT,
  LUMIX_POINT_COORD_BOTTOM_RIGHT,
} lumix_point_coord_e;

typedef struct {
  lumix_point_tag_e tag;
  lumix_point_coord_e coord;
  uint32_t x;
  uint32_t y;
} lumix_point_s;

typedef struct {
  lumix_point_s top_left;
  lumix_point_s bottom_right;
  bool rectangle;
} lumix_selection_s;

typedef struct {
  const char* key;
  const char* value;
} lumix_env_var_s;

typedef struct {
  void* nsview;
} lumix_platform_macos_s;

typedef struct {
  void* uiview;
} lumix_platform_ios_s;

typedef union {
  lumix_platform_macos_s macos;
  lumix_platform_ios_s ios;
} lumix_platform_u;

typedef struct {
  lumix_platform_e platform_tag;
  lumix_platform_u platform;
  void* userdata;
  double scale_factor;
  float font_size;
  const char* working_directory;
  const char* command;
  lumix_env_var_s* env_vars;
  size_t env_var_count;
  const char* initial_input;
} lumix_surface_config_s;

typedef struct {
  uint16_t columns;
  uint16_t rows;
  uint32_t width_px;
  uint32_t height_px;
  uint32_t cell_width_px;
  uint32_t cell_height_px;
} lumix_surface_size_s;

// Config types

// config.Color
typedef struct {
  uint8_t r;
  uint8_t g;
  uint8_t b;
} lumix_config_color_s;

// config.ColorList
typedef struct {
  const lumix_config_color_s* colors;
  size_t len;
} lumix_config_color_list_s;

// config.Palette
typedef struct {
  lumix_config_color_s colors[256];
} lumix_config_palette_s;

// apprt.Target.Key
typedef enum {
  LUMIX_TARGET_APP,
  LUMIX_TARGET_SURFACE,
} lumix_target_tag_e;

typedef union {
  lumix_surface_t surface;
} lumix_target_u;

typedef struct {
  lumix_target_tag_e tag;
  lumix_target_u target;
} lumix_target_s;

// apprt.action.SplitDirection
typedef enum {
  LUMIX_SPLIT_DIRECTION_RIGHT,
  LUMIX_SPLIT_DIRECTION_DOWN,
  LUMIX_SPLIT_DIRECTION_LEFT,
  LUMIX_SPLIT_DIRECTION_UP,
} lumix_action_split_direction_e;

// apprt.action.GotoSplit
typedef enum {
  LUMIX_GOTO_SPLIT_PREVIOUS,
  LUMIX_GOTO_SPLIT_NEXT,
  LUMIX_GOTO_SPLIT_UP,
  LUMIX_GOTO_SPLIT_LEFT,
  LUMIX_GOTO_SPLIT_DOWN,
  LUMIX_GOTO_SPLIT_RIGHT,
} lumix_action_goto_split_e;

// apprt.action.ResizeSplit.Direction
typedef enum {
  LUMIX_RESIZE_SPLIT_UP,
  LUMIX_RESIZE_SPLIT_DOWN,
  LUMIX_RESIZE_SPLIT_LEFT,
  LUMIX_RESIZE_SPLIT_RIGHT,
} lumix_action_resize_split_direction_e;

// apprt.action.ResizeSplit
typedef struct {
  uint16_t amount;
  lumix_action_resize_split_direction_e direction;
} lumix_action_resize_split_s;

// apprt.action.MoveTab
typedef struct {
  ssize_t amount;
} lumix_action_move_tab_s;

// apprt.action.GotoTab
typedef enum {
  LUMIX_GOTO_TAB_PREVIOUS = -1,
  LUMIX_GOTO_TAB_NEXT = -2,
  LUMIX_GOTO_TAB_LAST = -3,
} lumix_action_goto_tab_e;

// apprt.action.Fullscreen
typedef enum {
  LUMIX_FULLSCREEN_NATIVE,
  LUMIX_FULLSCREEN_NON_NATIVE,
  LUMIX_FULLSCREEN_NON_NATIVE_VISIBLE_MENU,
  LUMIX_FULLSCREEN_NON_NATIVE_PADDED_NOTCH,
} lumix_action_fullscreen_e;

// apprt.action.FloatWindow
typedef enum {
  LUMIX_FLOAT_WINDOW_ON,
  LUMIX_FLOAT_WINDOW_OFF,
  LUMIX_FLOAT_WINDOW_TOGGLE,
} lumix_action_float_window_e;

// apprt.action.SecureInput
typedef enum {
  LUMIX_SECURE_INPUT_ON,
  LUMIX_SECURE_INPUT_OFF,
  LUMIX_SECURE_INPUT_TOGGLE,
} lumix_action_secure_input_e;

// apprt.action.Inspector
typedef enum {
  LUMIX_INSPECTOR_TOGGLE,
  LUMIX_INSPECTOR_SHOW,
  LUMIX_INSPECTOR_HIDE,
} lumix_action_inspector_e;

// apprt.action.QuitTimer
typedef enum {
  LUMIX_QUIT_TIMER_START,
  LUMIX_QUIT_TIMER_STOP,
} lumix_action_quit_timer_e;

// apprt.action.DesktopNotification.C
typedef struct {
  const char* title;
  const char* body;
} lumix_action_desktop_notification_s;

// apprt.action.SetTitle.C
typedef struct {
  const char* title;
} lumix_action_set_title_s;

// apprt.action.Pwd.C
typedef struct {
  const char* pwd;
} lumix_action_pwd_s;

// terminal.MouseShape
typedef enum {
  LUMIX_MOUSE_SHAPE_DEFAULT,
  LUMIX_MOUSE_SHAPE_CONTEXT_MENU,
  LUMIX_MOUSE_SHAPE_HELP,
  LUMIX_MOUSE_SHAPE_POINTER,
  LUMIX_MOUSE_SHAPE_PROGRESS,
  LUMIX_MOUSE_SHAPE_WAIT,
  LUMIX_MOUSE_SHAPE_CELL,
  LUMIX_MOUSE_SHAPE_CROSSHAIR,
  LUMIX_MOUSE_SHAPE_TEXT,
  LUMIX_MOUSE_SHAPE_VERTICAL_TEXT,
  LUMIX_MOUSE_SHAPE_ALIAS,
  LUMIX_MOUSE_SHAPE_COPY,
  LUMIX_MOUSE_SHAPE_MOVE,
  LUMIX_MOUSE_SHAPE_NO_DROP,
  LUMIX_MOUSE_SHAPE_NOT_ALLOWED,
  LUMIX_MOUSE_SHAPE_GRAB,
  LUMIX_MOUSE_SHAPE_GRABBING,
  LUMIX_MOUSE_SHAPE_ALL_SCROLL,
  LUMIX_MOUSE_SHAPE_COL_RESIZE,
  LUMIX_MOUSE_SHAPE_ROW_RESIZE,
  LUMIX_MOUSE_SHAPE_N_RESIZE,
  LUMIX_MOUSE_SHAPE_E_RESIZE,
  LUMIX_MOUSE_SHAPE_S_RESIZE,
  LUMIX_MOUSE_SHAPE_W_RESIZE,
  LUMIX_MOUSE_SHAPE_NE_RESIZE,
  LUMIX_MOUSE_SHAPE_NW_RESIZE,
  LUMIX_MOUSE_SHAPE_SE_RESIZE,
  LUMIX_MOUSE_SHAPE_SW_RESIZE,
  LUMIX_MOUSE_SHAPE_EW_RESIZE,
  LUMIX_MOUSE_SHAPE_NS_RESIZE,
  LUMIX_MOUSE_SHAPE_NESW_RESIZE,
  LUMIX_MOUSE_SHAPE_NWSE_RESIZE,
  LUMIX_MOUSE_SHAPE_ZOOM_IN,
  LUMIX_MOUSE_SHAPE_ZOOM_OUT,
} lumix_action_mouse_shape_e;

// apprt.action.MouseVisibility
typedef enum {
  LUMIX_MOUSE_VISIBLE,
  LUMIX_MOUSE_HIDDEN,
} lumix_action_mouse_visibility_e;

// apprt.action.MouseOverLink
typedef struct {
  const char* url;
  size_t len;
} lumix_action_mouse_over_link_s;

// apprt.action.SizeLimit
typedef struct {
  uint32_t min_width;
  uint32_t min_height;
  uint32_t max_width;
  uint32_t max_height;
} lumix_action_size_limit_s;

// apprt.action.InitialSize
typedef struct {
  uint32_t width;
  uint32_t height;
} lumix_action_initial_size_s;

// apprt.action.CellSize
typedef struct {
  uint32_t width;
  uint32_t height;
} lumix_action_cell_size_s;

// renderer.Health
typedef enum {
  LUMIX_RENDERER_HEALTH_OK,
  LUMIX_RENDERER_HEALTH_UNHEALTHY,
} lumix_action_renderer_health_e;

// apprt.action.KeySequence
typedef struct {
  bool active;
  lumix_input_trigger_s trigger;
} lumix_action_key_sequence_s;

// apprt.action.ColorKind
typedef enum {
  LUMIX_ACTION_COLOR_KIND_FOREGROUND = -1,
  LUMIX_ACTION_COLOR_KIND_BACKGROUND = -2,
  LUMIX_ACTION_COLOR_KIND_CURSOR = -3,
} lumix_action_color_kind_e;

// apprt.action.ColorChange
typedef struct {
  lumix_action_color_kind_e kind;
  uint8_t r;
  uint8_t g;
  uint8_t b;
} lumix_action_color_change_s;

// apprt.action.ConfigChange
typedef struct {
  lumix_config_t config;
} lumix_action_config_change_s;

// apprt.action.ReloadConfig
typedef struct {
  bool soft;
} lumix_action_reload_config_s;

// apprt.action.OpenUrlKind
typedef enum {
  LUMIX_ACTION_OPEN_URL_KIND_UNKNOWN,
  LUMIX_ACTION_OPEN_URL_KIND_TEXT,
} lumix_action_open_url_kind_e;

// apprt.action.OpenUrl.C
typedef struct {
  lumix_action_open_url_kind_e kind;
  const char* url;
  uintptr_t len;
} lumix_action_open_url_s;

// apprt.surface.Message.ChildExited
typedef struct {
  uint32_t exit_code;
  uint64_t timetime_ms;
} lumix_surface_message_childexited_s;

// terminal.osc.Command.ProgressReport.State
typedef enum {
  LUMIX_PROGRESS_STATE_REMOVE,
  LUMIX_PROGRESS_STATE_SET,
  LUMIX_PROGRESS_STATE_ERROR,
  LUMIX_PROGRESS_STATE_INDETERMINATE,
  LUMIX_PROGRESS_STATE_PAUSE,
} lumix_terminal_osc_command_progressreport_state_e;

// terminal.osc.Command.ProgressReport.C
typedef struct {
  lumix_terminal_osc_command_progressreport_state_e state;
  // -1 if no progress was reported, otherwise 0-100 indicating percent
  // completeness.
  int8_t progress;
} lumix_terminal_osc_command_progressreport_s;

// apprt.Action.Key
typedef enum {
  LUMIX_ACTION_QUIT,
  LUMIX_ACTION_NEW_WINDOW,
  LUMIX_ACTION_NEW_TAB,
  LUMIX_ACTION_CLOSE_TAB,
  LUMIX_ACTION_NEW_SPLIT,
  LUMIX_ACTION_CLOSE_ALL_WINDOWS,
  LUMIX_ACTION_TOGGLE_MAXIMIZE,
  LUMIX_ACTION_TOGGLE_FULLSCREEN,
  LUMIX_ACTION_TOGGLE_TAB_OVERVIEW,
  LUMIX_ACTION_TOGGLE_WINDOW_DECORATIONS,
  LUMIX_ACTION_TOGGLE_QUICK_TERMINAL,
  LUMIX_ACTION_TOGGLE_COMMAND_PALETTE,
  LUMIX_ACTION_TOGGLE_VISIBILITY,
  LUMIX_ACTION_MOVE_TAB,
  LUMIX_ACTION_GOTO_TAB,
  LUMIX_ACTION_GOTO_SPLIT,
  LUMIX_ACTION_RESIZE_SPLIT,
  LUMIX_ACTION_EQUALIZE_SPLITS,
  LUMIX_ACTION_TOGGLE_SPLIT_ZOOM,
  LUMIX_ACTION_PRESENT_TERMINAL,
  LUMIX_ACTION_SIZE_LIMIT,
  LUMIX_ACTION_RESET_WINDOW_SIZE,
  LUMIX_ACTION_INITIAL_SIZE,
  LUMIX_ACTION_CELL_SIZE,
  LUMIX_ACTION_RENDER,
  LUMIX_ACTION_INSPECTOR,
  LUMIX_ACTION_SHOW_GTK_INSPECTOR,
  LUMIX_ACTION_RENDER_INSPECTOR,
  LUMIX_ACTION_DESKTOP_NOTIFICATION,
  LUMIX_ACTION_SET_TITLE,
  LUMIX_ACTION_PROMPT_TITLE,
  LUMIX_ACTION_PWD,
  LUMIX_ACTION_MOUSE_SHAPE,
  LUMIX_ACTION_MOUSE_VISIBILITY,
  LUMIX_ACTION_MOUSE_OVER_LINK,
  LUMIX_ACTION_RENDERER_HEALTH,
  LUMIX_ACTION_OPEN_CONFIG,
  LUMIX_ACTION_QUIT_TIMER,
  LUMIX_ACTION_FLOAT_WINDOW,
  LUMIX_ACTION_SECURE_INPUT,
  LUMIX_ACTION_KEY_SEQUENCE,
  LUMIX_ACTION_COLOR_CHANGE,
  LUMIX_ACTION_RELOAD_CONFIG,
  LUMIX_ACTION_CONFIG_CHANGE,
  LUMIX_ACTION_CLOSE_WINDOW,
  LUMIX_ACTION_RING_BELL,
  LUMIX_ACTION_UNDO,
  LUMIX_ACTION_REDO,
  LUMIX_ACTION_CHECK_FOR_UPDATES,
  LUMIX_ACTION_OPEN_URL,
  LUMIX_ACTION_SHOW_CHILD_EXITED,
  LUMIX_ACTION_PROGRESS_REPORT,
  LUMIX_ACTION_SHOW_ON_SCREEN_KEYBOARD,
} lumix_action_tag_e;

typedef union {
  lumix_action_split_direction_e new_split;
  lumix_action_fullscreen_e toggle_fullscreen;
  lumix_action_move_tab_s move_tab;
  lumix_action_goto_tab_e goto_tab;
  lumix_action_goto_split_e goto_split;
  lumix_action_resize_split_s resize_split;
  lumix_action_size_limit_s size_limit;
  lumix_action_initial_size_s initial_size;
  lumix_action_cell_size_s cell_size;
  lumix_action_inspector_e inspector;
  lumix_action_desktop_notification_s desktop_notification;
  lumix_action_set_title_s set_title;
  lumix_action_pwd_s pwd;
  lumix_action_mouse_shape_e mouse_shape;
  lumix_action_mouse_visibility_e mouse_visibility;
  lumix_action_mouse_over_link_s mouse_over_link;
  lumix_action_renderer_health_e renderer_health;
  lumix_action_quit_timer_e quit_timer;
  lumix_action_float_window_e float_window;
  lumix_action_secure_input_e secure_input;
  lumix_action_key_sequence_s key_sequence;
  lumix_action_color_change_s color_change;
  lumix_action_reload_config_s reload_config;
  lumix_action_config_change_s config_change;
  lumix_action_open_url_s open_url;
  lumix_surface_message_childexited_s child_exited;
  lumix_terminal_osc_command_progressreport_s progress_report;
} lumix_action_u;

typedef struct {
  lumix_action_tag_e tag;
  lumix_action_u action;
} lumix_action_s;

typedef void (*lumix_runtime_wakeup_cb)(void*);
typedef void (*lumix_runtime_read_clipboard_cb)(void*,
                                                  lumix_clipboard_e,
                                                  void*);
typedef void (*lumix_runtime_confirm_read_clipboard_cb)(
    void*,
    const char*,
    void*,
    lumix_clipboard_request_e);
typedef void (*lumix_runtime_write_clipboard_cb)(void*,
                                                   const char*,
                                                   lumix_clipboard_e,
                                                   bool);
typedef void (*lumix_runtime_close_surface_cb)(void*, bool);
typedef bool (*lumix_runtime_action_cb)(lumix_app_t,
                                          lumix_target_s,
                                          lumix_action_s);

typedef struct {
  void* userdata;
  bool supports_selection_clipboard;
  lumix_runtime_wakeup_cb wakeup_cb;
  lumix_runtime_action_cb action_cb;
  lumix_runtime_read_clipboard_cb read_clipboard_cb;
  lumix_runtime_confirm_read_clipboard_cb confirm_read_clipboard_cb;
  lumix_runtime_write_clipboard_cb write_clipboard_cb;
  lumix_runtime_close_surface_cb close_surface_cb;
} lumix_runtime_config_s;

// apprt.ipc.Target.Key
typedef enum {
  LUMIX_IPC_TARGET_CLASS,
  LUMIX_IPC_TARGET_DETECT,
} lumix_ipc_target_tag_e;

typedef union {
  char *klass;
} lumix_ipc_target_u;

typedef struct {
  lumix_ipc_target_tag_e tag;
  lumix_ipc_target_u target;
} chostty_ipc_target_s;

// apprt.ipc.Action.NewWindow
typedef struct {
  // This should be a null terminated list of strings.
  const char **arguments;
} lumix_ipc_action_new_window_s;

typedef union {
  lumix_ipc_action_new_window_s new_window;
} lumix_ipc_action_u;

// apprt.ipc.Action.Key
typedef enum {
  LUMIX_IPC_ACTION_NEW_WINDOW,
} lumix_ipc_action_tag_e;

//-------------------------------------------------------------------
// Published API

int lumix_init(uintptr_t, char**);
void lumix_cli_try_action(void);
lumix_info_s lumix_info(void);
const char* lumix_translate(const char*);
void lumix_string_free(lumix_string_s);

lumix_config_t lumix_config_new();
void lumix_config_free(lumix_config_t);
lumix_config_t lumix_config_clone(lumix_config_t);
void lumix_config_load_cli_args(lumix_config_t);
void lumix_config_load_default_files(lumix_config_t);
void lumix_config_load_recursive_files(lumix_config_t);
void lumix_config_finalize(lumix_config_t);
bool lumix_config_get(lumix_config_t, void*, const char*, uintptr_t);
lumix_input_trigger_s lumix_config_trigger(lumix_config_t,
                                               const char*,
                                               uintptr_t);
uint32_t lumix_config_diagnostics_count(lumix_config_t);
lumix_diagnostic_s lumix_config_get_diagnostic(lumix_config_t, uint32_t);
lumix_string_s lumix_config_open_path(void);

lumix_app_t lumix_app_new(const lumix_runtime_config_s*,
                              lumix_config_t);
void lumix_app_free(lumix_app_t);
void lumix_app_tick(lumix_app_t);
void* lumix_app_userdata(lumix_app_t);
void lumix_app_set_focus(lumix_app_t, bool);
bool lumix_app_key(lumix_app_t, lumix_input_key_s);
bool lumix_app_key_is_binding(lumix_app_t, lumix_input_key_s);
void lumix_app_keyboard_changed(lumix_app_t);
void lumix_app_open_config(lumix_app_t);
void lumix_app_update_config(lumix_app_t, lumix_config_t);
bool lumix_app_needs_confirm_quit(lumix_app_t);
bool lumix_app_has_global_keybinds(lumix_app_t);
void lumix_app_set_color_scheme(lumix_app_t, lumix_color_scheme_e);

lumix_surface_config_s lumix_surface_config_new();

lumix_surface_t lumix_surface_new(lumix_app_t,
                                      const lumix_surface_config_s*);
void lumix_surface_free(lumix_surface_t);
void* lumix_surface_userdata(lumix_surface_t);
lumix_app_t lumix_surface_app(lumix_surface_t);
lumix_surface_config_s lumix_surface_inherited_config(lumix_surface_t);
void lumix_surface_update_config(lumix_surface_t, lumix_config_t);
bool lumix_surface_needs_confirm_quit(lumix_surface_t);
bool lumix_surface_process_exited(lumix_surface_t);
void lumix_surface_refresh(lumix_surface_t);
void lumix_surface_draw(lumix_surface_t);
void lumix_surface_set_content_scale(lumix_surface_t, double, double);
void lumix_surface_set_focus(lumix_surface_t, bool);
void lumix_surface_set_occlusion(lumix_surface_t, bool);
void lumix_surface_set_size(lumix_surface_t, uint32_t, uint32_t);
lumix_surface_size_s lumix_surface_size(lumix_surface_t);
void lumix_surface_set_color_scheme(lumix_surface_t,
                                      lumix_color_scheme_e);
lumix_input_mods_e lumix_surface_key_translation_mods(lumix_surface_t,
                                                          lumix_input_mods_e);
void lumix_surface_commands(lumix_surface_t, lumix_command_s**, size_t*);
bool lumix_surface_key(lumix_surface_t, lumix_input_key_s);
bool lumix_surface_key_is_binding(lumix_surface_t, lumix_input_key_s);
void lumix_surface_text(lumix_surface_t, const char*, uintptr_t);
void lumix_surface_preedit(lumix_surface_t, const char*, uintptr_t);
bool lumix_surface_mouse_captured(lumix_surface_t);
bool lumix_surface_mouse_button(lumix_surface_t,
                                  lumix_input_mouse_state_e,
                                  lumix_input_mouse_button_e,
                                  lumix_input_mods_e);
void lumix_surface_mouse_pos(lumix_surface_t,
                               double,
                               double,
                               lumix_input_mods_e);
void lumix_surface_mouse_scroll(lumix_surface_t,
                                  double,
                                  double,
                                  lumix_input_scroll_mods_t);
void lumix_surface_mouse_pressure(lumix_surface_t, uint32_t, double);
void lumix_surface_ime_point(lumix_surface_t, double*, double*);
void lumix_surface_request_close(lumix_surface_t);
void lumix_surface_split(lumix_surface_t, lumix_action_split_direction_e);
void lumix_surface_split_focus(lumix_surface_t,
                                 lumix_action_goto_split_e);
void lumix_surface_split_resize(lumix_surface_t,
                                  lumix_action_resize_split_direction_e,
                                  uint16_t);
void lumix_surface_split_equalize(lumix_surface_t);
bool lumix_surface_binding_action(lumix_surface_t, const char*, uintptr_t);
void lumix_surface_complete_clipboard_request(lumix_surface_t,
                                                const char*,
                                                void*,
                                                bool);
bool lumix_surface_has_selection(lumix_surface_t);
bool lumix_surface_read_selection(lumix_surface_t, lumix_text_s*);
bool lumix_surface_read_text(lumix_surface_t,
                               lumix_selection_s,
                               lumix_text_s*);
void lumix_surface_free_text(lumix_surface_t, lumix_text_s*);

#ifdef __APPLE__
void lumix_surface_set_display_id(lumix_surface_t, uint32_t);
void* lumix_surface_quicklook_font(lumix_surface_t);
bool lumix_surface_quicklook_word(lumix_surface_t, lumix_text_s*);
#endif

lumix_inspector_t lumix_surface_inspector(lumix_surface_t);
void lumix_inspector_free(lumix_surface_t);
void lumix_inspector_set_focus(lumix_inspector_t, bool);
void lumix_inspector_set_content_scale(lumix_inspector_t, double, double);
void lumix_inspector_set_size(lumix_inspector_t, uint32_t, uint32_t);
void lumix_inspector_mouse_button(lumix_inspector_t,
                                    lumix_input_mouse_state_e,
                                    lumix_input_mouse_button_e,
                                    lumix_input_mods_e);
void lumix_inspector_mouse_pos(lumix_inspector_t, double, double);
void lumix_inspector_mouse_scroll(lumix_inspector_t,
                                    double,
                                    double,
                                    lumix_input_scroll_mods_t);
void lumix_inspector_key(lumix_inspector_t,
                           lumix_input_action_e,
                           lumix_input_key_e,
                           lumix_input_mods_e);
void lumix_inspector_text(lumix_inspector_t, const char*);

#ifdef __APPLE__
bool lumix_inspector_metal_init(lumix_inspector_t, void*);
void lumix_inspector_metal_render(lumix_inspector_t, void*, void*);
bool lumix_inspector_metal_shutdown(lumix_inspector_t);
#endif

// APIs I'd like to get rid of eventually but are still needed for now.
// Don't use these unless you know what you're doing.
void lumix_set_window_background_blur(lumix_app_t, void*);

// Benchmark API, if available.
bool lumix_benchmark_cli(const char*, const char*);

#ifdef __cplusplus
}
#endif

#endif /* LUMIX_H */
