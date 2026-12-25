#include "flutter_window.h"

#include <optional>
#include <commdlg.h>
#include <mmsystem.h>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>
#include <string>

#include "flutter/generated_plugin_registrant.h"

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  using Value = flutter::EncodableValue;
  flutter::MethodChannel<Value> documents(
      flutter_controller_->engine()->messenger(), "chelkhe/documents",
      &flutter::StandardMethodCodec::GetInstance());
  documents.SetMethodCallHandler([this](const auto& call, auto result) {
    const auto& verb = call.method_name();
    if (verb == "stopSound") {
      PlaySoundW(nullptr, nullptr, 0);
      result->Success();
      return;
    }
    if (!call.arguments()) { result->Error("argument","Missing path"); return; }
    const auto& args = std::get<flutter::EncodableMap>(*call.arguments());
    const auto& utf8 = std::get<std::string>(args.at(Value("path")));
    int n = MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, utf8.c_str(), -1, nullptr, 0);
    if (!n) { result->Error("path","Invalid file path"); return; }
    std::wstring path(n, L'\0');
    MultiByteToWideChar(CP_UTF8, 0, utf8.c_str(), -1, &path[0], n);
    if (verb == "playSound") {
      result->Success(Value(PlaySoundW(path.c_str(), nullptr, SND_ASYNC | SND_FILENAME | SND_NODEFAULT) != FALSE));
      return;
    }
    if (verb != "save" && verb != "open") { result->NotImplemented(); return; }
    const bool save = verb == "save";
    wchar_t file[32768] = {};
    if (save) wcscpy_s(file, L"chuvash-progress.json");
    OPENFILENAMEW dlg{};
    dlg.lStructSize = sizeof(dlg);
    dlg.hwndOwner = GetHandle();
    dlg.lpstrFile = file;
    dlg.nMaxFile = _countof(file);
    dlg.lpstrFilter = L"JSON\0*.json\0\0";
    dlg.lpstrDefExt = L"json";
    dlg.Flags = OFN_NOCHANGEDIR | OFN_PATHMUSTEXIST | OFN_EXPLORER |
        (save ? OFN_OVERWRITEPROMPT : OFN_FILEMUSTEXIST);
    if (!(save ? GetSaveFileNameW(&dlg) : GetOpenFileNameW(&dlg))) {
      result->Success(Value(false));
      return;
    }
    WIN32_FILE_ATTRIBUTE_DATA attrs{};
    if (!save && (!GetFileAttributesExW(file, GetFileExInfoStandard, &attrs) ||
                  attrs.nFileSizeHigh || attrs.nFileSizeLow > 32 * 1024 * 1024)) {
      result->Error("size","Invalid file or size over 32 MB");
      return;
    }
    if (!CopyFileW(save ? path.c_str() : file, save ? file : path.c_str(), FALSE)) {
      result->Error("copy","File copy failed");
      return;
    }
    result->Success(Value(true));
  });
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
