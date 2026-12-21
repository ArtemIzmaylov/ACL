////////////////////////////////////////////////////////////////////////////////
//
//  Project:   Artem's Controls Library aka ACL
//             v7.0
//
//  Purpose:   Gtk3 Adapters and Helpers
//
//  Author:    Artem Izmaylov
//             © 2006-2026
//             www.aimp.ru
//
//  FPC:       OK
//
unit ACL.UI.Core.Impl.Gtk3;

{$I ACL.Config.inc}

{$SCOPEDENUMS ON}

{.$DEFINE DEBUG_GRAB_INPUT}
{$MESSAGE WARN 'Gtk3: проблемы с кэпчей - неправильные координаты'}
interface

uses
  LCLIntf,
  LCLType,
  LMessages,
  Messages,
  // Gtk
  Cairo,
  Gtk3Int,
  Gtk3Objects,
  Gtk3Procs,
  Gtk3WSControls,
  Gtk3WSForms,
  Gtk3Widgets,
  LazCairo1,
  LazGObject2,
  LazGlib2,
  LazGtk3,
  LazGdk3,
  LazGdkPixbuf2,
  WSLCLClasses,
  WSProc,
  // System
  Classes,
  Generics.Collections,
  Math,
  System.UITypes,
  SysUtils,
  Types,
  // ACL
  ACL.Classes,
  ACL.Graphics,
  ACL.Geometry,
  ACL.Geometry.Utils,
  ACL.Utils.Common,
  ACL.Utils.DPIAware,
  ACL.Utils.Logger,
  // VCL
  Graphics,
  Controls,
  Forms;

type

  { TGtkApp }

  TGtkEventCallback = procedure (AType: TGdkEventType; AEvent: PGdkEvent; var AHandled: Boolean) of object;

  TGtkApp = class
  strict private
    class var FFreeNotifier: TACLComponentFreeNotifier;
    class var FHandlerInit: Boolean;
    class var FHooks: TList<TGtkEventCallback>;
    class var FInputTarget: PGtkWidget;
    class var FInputTargetWnd: TWinControl;
    class var FOldExceptionHandler: TExceptionEvent;
    class var FGrabbedDevice: PGdkDevice;
    class var FGrabbedInputControl: TWinControl;
    class var FGrabbedInputError: string;

    class procedure Handler(event: PGdkEvent; data: gpointer); cdecl; static;
    class procedure HandlerException(Sender: TObject; Error: Exception);
    class procedure HandlerInit;
    class procedure HandlerOnDestroy(data: gpointer); cdecl; static;
    class procedure HandlerRemoving(Sender: TComponent);
    class procedure TranslateCoords(ATarget: PGtkWidget; AEvent: PGdkEvent);
  public
    class var ActiveDialog: PGtkDialog;

    class constructor Create;
    class destructor Destroy;
    class procedure ProcessMessages;

    // Global Hooks
    class procedure CallbackForPopupWindow(
      AType: TGdkEventType; AEvent: PGdkEvent; var AHandled: Boolean);
    class procedure GrabInput(AControl: TWinControl; ACallback: TGtkEventCallback);
    class function IsGrabbedInputAborted: Boolean;
    class function IsInputEvent(AEvent: PGdkEvent): Boolean;
    class function IsLooseFocusEvent(AEvent: PGdkEvent): Boolean;
    class procedure UngrabInput(AControl: TWinControl);

    // Local Hooks
    class procedure Hook(ACallback: TGtkEventCallback);
    class procedure Unhook; overload;
    class procedure Unhook(ACallback: TGtkEventCallback); overload;
    class procedure SetInputRedirection(AControl: TWinControl);
  end;

  { TACLWSForm }

  TACLWSForm = class(TGtk3WSCustomForm)
  strict private
    class procedure BlockTransientWindow(AWindow: PGtkWindow; AState: Boolean);
  protected
    class procedure CheckAndFixGeometry(ACtrl: TWinControl);
    class function IsTopLevel(AForm: TCustomForm): Boolean;
  published
    class function CreateHandle(const AWinControl: TWinControl;
      const AParams: TCreateParams): TLCLHandle; override;
    class procedure SetAlphaBlend(const ACustomForm: TCustomForm;
      const AlphaBlend: Boolean; const Alpha: Byte); override;
    class procedure SetBorderIcons(const AForm: TCustomForm;
      const ABorderIcons: TBorderIcons); override;
    class procedure SetFormStyle(const AForm: TCustomform;
      const AFormStyle, AOldFormStyle: TFormStyle); override;
    class procedure SetIcon(const AForm: TCustomForm; const Small, Big: HICON); override;
    class procedure SetRealPopupParent(const AForm, APopupParent: TCustomForm); override;
    class procedure ShowHide(const AWinControl: TWinControl); override;
  end;

  { TACLWSAdvancedForm }

  TACLWSAdvancedForm = class(TACLWSForm);

  { TACLWSHintWindow }

  TACLWSHintWindow = class(TACLWSAdvancedForm)
  published
    class function CreateHandle(const AWinControl: TWinControl;
      const AParams: TCreateParams): TLCLHandle; override;
    class procedure SetRealPopupParent(
      const AForm, APopupParent: TCustomForm); override;
  end;

  { TACLWSCustomControl }

  TACLWSCustomControl = class(TGtk3WSWinControl)
  published
    class function CreateHandle(
      const AControl: TWinControl;
      const AParams: TCreateParams): TLCLHandle; override;
    class function GetText(
      const AWinControl: TWinControl; var AText: String): Boolean; override;
    class procedure SetBorderStyle(const AWinControl: TWinControl;
      const ABorderStyle: TBorderStyle); override;
    class procedure SetOpacity(const AWinControl: TWinControl; AOpacity: Byte);
  end;

  { TACLWSPopupControl }

  TACLWSPopupControl = class(TACLWSCustomControl)
  published
    class function CreateHandle(const AWinControl: TWinControl;
      const AParams: TCreateParams): TLCLHandle; override;
    class procedure ShowHide(const AWinControl: TWinControl); override;
  end;

  { TACLWSPopupWindow }

  TACLWSPopupWindow = class(TACLWSAdvancedForm);

  { TACLWSScrollingControl }

  TACLWSScrollingControl = class(TACLWSCustomControl)
  public
    class procedure DispatchNonClientMessage(
      AControl: TWinControl; var AMessage: TMessage); static;
  end;

  { TACLStartDragHelper }

  TACLStartDragHelper = class
  strict private type
    TDragState = (None, Started, Canceled);
  strict private
    class var FDragState: TDragState;
    class var FDragTarget: TRect;
    class procedure DoDragEvents(AType: TGdkEventType; AEvent: PGdkEvent; var AHandled: Boolean);
  public
    class function Check(AControl: TWinControl; X, Y, AThreshold: Integer): Boolean;
  end;

  { TWindowPlacement }

  TWindowPlacement = record
    Length, Flags: Integer;
    rcNormalPosition: TRect;
  end;

function FindVCLWindow(const P: TPoint): TWinControl;
function GetWindowPlacement(AHandle: TWndHandle; var APlacement: TWindowPlacement): Boolean;
function IsAlphaComposingSupports: Boolean;
function LoadDialogIcon(AOwnerWnd: TWndHandle; AType: TMsgDlgType; ASize: Integer): TACLDib;
procedure LoadSystemThemedCursors;
procedure SetDragImageListOpacity(Opacity: Byte);
procedure SetWindowStayOnTop(AWnd: TWndHandle; AValue: Boolean);

function GtkNCGetCursor(AHitCode: Integer): TCursor;
function GtkNCProcessMessage(AForm: TCustomForm; var Msg: TLMMouse): Boolean;
procedure GtkNCStartDrag(AForm: TCustomForm; ALocalX, ALocalY, AHitCode: Integer; AImmediately: Boolean = False);

function GtkLoadStockIcon(AWidget: PGtkWidget; AName: PChar; ASize: Integer): TACLDib;
implementation

uses
  ACL.UI.Core.Impl.Gtk3.Widgets,
  ACL.UI.Controls.Base,
  ACL.UI.Forms.Base,
  ACL.UI.Resources;

type
  TFormAccess = class(TForm);
  TGtk3WidgetAccess = class(TGtk3Widget);
  TGtk3WidgetSetAccess = class(TGtk3WidgetSet);

procedure InitGtk3;
var
  LCss: string;
  LCssProvider: PGtkCssProvider;
  LOption: gboolean;
begin
  // Возвращаемся к скроллбарам старого стиля, потому что:
  // 1) Старые скроллбары не висят поверх контента, загораживая его собой при работе
  // 2) Старые скроллбары не прячутся при потере фокуса (этот механизм вообще не работает в дроп-листах)
  // 3) Старые скроллбары не требуют принудительной отрисовки фона под собой (пробовал для решения п.1)
  // 4) ApplyCustomScrollbarStyles из GTK3WidgetSet.AppInit делает дырку под size-grip,
  //    тем самым ломая ситуации, когда скроллбар в контроле только один.
  if AppInitialized in Application.Flags then
    WriteLn('Gtk3: setup failed, app is already initialized');
  LOption := False;
  GTK3WidgetSet.OverlayScrolling := LOption;
  g_object_get(gtk_settings_get_default, 'gtk-overlay-scrolling', [@LOption, nil]);

  // Hide ugly dashed lines around ScrolledWindow (affected to all CustomControls and Forms)
  // https://askubuntu.com/questions/1071005/xubuntu-18-04-lts-ugly-lines-when-scrollbar-active/1071108#1071108
  // https://unix.stackexchange.com/questions/251743/dashed-line-on-top-and-below-a-window-when-window-scrolling-is-required
  LCss :=
   'scrolledwindow undershoot.top, ' +
   'scrolledwindow undershoot.right, ' +
   'scrolledwindow undershoot.bottom, ' +
   'scrolledwindow undershoot.left { background-image: none; } ';
  //Format('scrollbar.horizontal, scrollbar.vertical, scrolledwindow junction { border-color: %0:s; background-color: %0:s; }', ['white']);
  // // scrollbar slider
  LCssProvider := gtk_css_provider_new();
  gtk_css_provider_load_from_data(LCssProvider, PgChar(LCss), Length(LCss), nil);
  gtk_style_context_add_provider_for_screen(gdk_screen_get_default(),
    PGtkStyleProvider(LCssProvider), GTK_STYLE_PROVIDER_PRIORITY_APPLICATION);
end;

function FindVCLWindow(const P: TPoint): TWinControl;
begin
  Result := FindLCLWindow(P);
end;

function GetWindowPlacement(AHandle: TWndHandle; var APlacement: TWindowPlacement): Boolean;
var
  LWindow: TACLGtk3AdvancedWindow;
  LWindowState: TGdkWindowState;
begin
  Result :=
    (GetWindowRect(AHandle, APlacement.rcNormalPosition) <> 0) and
    (Safe.Cast(TObject(AHandle), TACLGtk3AdvancedWindow, LWindow)) and
    (wtWindow in LWindow.WidgetType) and LWindow.WidgetMapped;
  if Result then
  begin
    APlacement.Flags := 0;
    LWindowState := LWindow.GetWindowState;
    if GDK_WINDOW_STATE_MAXIMIZED in LWindowState then
    begin
      if not LWindow.RestoredBounds.IsEmpty then
        APlacement.rcNormalPosition := LWindow.RestoredBounds;
      if GDK_WINDOW_STATE_ICONIFIED in LWindowState then
        APlacement.Flags := APlacement.Flags or WPF_RESTORETOMAXIMIZED;
    end;
  end;
end;

function GtkLoadStockIcon(AWidget: PGtkWidget; AName: PChar; ASize: Integer): TACLDib;
var
  LError: PGError;
  LIcon: PGdkPixbuf;
  LIconSet: PGtkIconTheme;
  I: Integer;
begin
  Result := nil;
  LError := nil;
  LIcon := gtk_icon_theme_load_icon(gtk_icon_theme_get_default, AName, ASize, [], @LError);
  if LIcon <> nil then
  try
    Result := TACLDib.Create;
    Result.Assign(LIcon);
  finally
    g_object_unref(LIcon);
  end;
  g_clear_error(@LError);
end;

function GtkNCGetCursor(AHitCode: Integer): TCursor;
const
  CursorMap: array [HTLEFT..HTBOTTOMRIGHT] of TCursor = (
    crSizeWE, crSizeWE, crSizeNS, crSizeNW,
    crSizeNE, crSizeNS, crSizeSW, crSizeSE
 );
begin
  case AHitCode of
    HTLEFT..HTBOTTOMRIGHT:
      Result := CursorMap[AHitCode];
  else
    Result := crArrow;
  end;
end;

function GtkNCProcessMessage(AForm: TCustomForm; var Msg: TLMMouse): Boolean;
var
  LHitCode: Integer;
  LPoint: TSmallPoint;
begin
  Result := False;
  case Msg.Msg of
    LM_LBUTTONDBLCLK:
      begin
        LHitCode := TACLControls.NCHitTest(AForm, Msg);
        if LHitCode = HTCAPTION then
        begin
          if AForm.WindowState = wsMaximized then
            AForm.WindowState := wsNormal
          else
            AForm.WindowState := wsMaximized;
        end;
        Result := LHitCode <> HTCLIENT;
      end;

    LM_LBUTTONDOWN:
    begin
      LHitCode := TACLControls.NCHitTest(AForm, Msg);
      case LHitCode of
        HTLEFT..HTBOTTOMRIGHT:
          GtkNCStartDrag(AForm, Msg.XPos, Msg.YPos, LHitCode, True);
        HTCAPTION:
          GtkNCStartDrag(AForm, Msg.XPos, Msg.YPos, LHitCode, False);
        HTSYSMENU:
          gdk_window_show_window_menu(TGtk3Widget(AForm.Handle).GetWindow, gtk_get_current_event);
      end;
      Result := LHitCode <> HTCLIENT;
    end
  end;
end;

procedure GtkNCStartDrag(AForm: TCustomForm; ALocalX, ALocalY, AHitCode: Integer; AImmediately: Boolean);
const
  BorderMap: array[HTLEFT..HTBOTTOMRIGHT] of TGdkWindowEdge = (
    GDK_WINDOW_EDGE_WEST, GDK_WINDOW_EDGE_EAST,
    GDK_WINDOW_EDGE_NORTH, GDK_WINDOW_EDGE_NORTH_WEST, GDK_WINDOW_EDGE_NORTH_EAST,
    GDK_WINDOW_EDGE_SOUTH, GDK_WINDOW_EDGE_SOUTH_WEST, GDK_WINDOW_EDGE_SOUTH_EAST
  );
var
  LDragThreshold: Integer;
  //LXPos, LYPos: gint;
  LPoint: TPoint;
  LWindow: PGtkWindow;
begin
  LDragThreshold := dpiApply(Mouse.DragThreshold, acGetCurrentDpi(AForm));
  if AImmediately or TACLStartDragHelper.Check(AForm, ALocalX, ALocalY, LDragThreshold) then
  begin
    TFormAccess(AForm).MouseCapture := False;
    LWindow := PGtkWindow(TGtk3Widget(AForm.Handle).Widget);
    LPoint := AForm.ClientToScreen(Point(ALocalX, ALocalY));
    case AHitCode of
      HTLEFT..HTBOTTOMRIGHT:
        LWindow^.begin_resize_drag(BorderMap[AHitCode], 1, LPoint.X, LPoint.Y, GDK_CURRENT_TIME);
    else
      begin
        //LXPos := 0; LYPos := 0;
        //LWindow^.window^.get_origin(@LXPos, @LYPos);
        //LWindow^.window^.move(LXPos, LYPos);
        LWindow^.window^.begin_move_drag(1, LPoint.X, LPoint.Y, GDK_CURRENT_TIME);
      end;
    end;
  end;
end;

function IsAlphaComposingSupports: Boolean;
begin
  Result := TGdkScreen.get_default^.is_composited;
end;

function IsChild(AChild, AParent: PGtkWidget): Boolean;
begin
  while AChild <> nil do
  begin
    if AChild = AParent then
      Exit(True);
    AChild := AChild.parent;
  end;
  Result := False;
end;

function LoadDialogIcon(AOwnerWnd: TWndHandle; AType: TMsgDlgType; ASize: Integer): TACLDib;
const
  Map: array[TMsgDlgType] of PChar = (
    'gtk-dialog-warning', 'gtk-dialog-error', 'gtk-dialog-info', 'gtk-dialog-question', ''
  );
begin
  Result := GtkLoadStockIcon(nil, Map[AType], ASize);
end;

function LoadSystemCursor(const AName: Pgchar): HCURSOR;
var
  LCursor: TGtk3Cursor;
  LHandle: PGdkCursor;
begin
  LCursor := TGtk3Cursor.Create(GDK_Arrow);
  LHandle := gdk_cursor_new_from_name(gdk_display_get_default, AName);
  // TODO: make the patch to overload version of TGtk3Cursor.Create
  if LHandle <> nil then
  begin
    LCursor.Handle^.unref;
    PPointer(@LCursor.Handle)^ := LHandle;
  end;
  Result := HCURSOR(LCursor);
end;

procedure LoadSystemThemedCursors;
begin
  Screen.Cursors[crDrag]       := LoadSystemCursor('default');
  Screen.Cursors[crNoDrop]     := LoadSystemCursor('not-allowed');
  Screen.Cursors[crDragRemove] := LoadSystemCursor('not-allowed');
end;

procedure ReleaseInputGrab;
var
  LDisplay: PGdkDisplay;
  LSeat: PGdkSeat;
begin
  LDisplay := gdk_display_get_default();
  if LDisplay <> nil then
  begin
    LSeat := gdk_display_get_default_seat(LDisplay);
    if LSeat <> nil then
    begin
      ReleaseCapture;
      gdk_seat_ungrab(LSeat);
    end;
  end;
end;

procedure SetDragImageListOpacity(Opacity: Byte);
var
  LWnd: PGtkWindow;
begin
  if Assigned(GTK3WidgetSet) then
  begin
    LWnd := PGtkWindow(TGtk3WidgetSetAccess(GTK3WidgetSet).FDragImageList);
    if LWnd <> nil then
      LWnd^.set_opacity(Opacity / 255);
  end;
end;

procedure SetWindowStayOnTop(AWnd: TWndHandle; AValue: Boolean);
var
  LWindow: TGtk3Widget;
begin
  if Safe.Cast(TObject(AWnd), TGtk3Window, LWindow) then
    LWindow.GetWindow.set_keep_above(AValue);
end;

function WidgetSet: TGtk3WidgetSetAccess;
begin
  Result := TGtk3WidgetSetAccess(GTK3WidgetSet);
end;

{ TACLStartDragHelper }

class function TACLStartDragHelper.Check(AControl: TWinControl; X, Y, AThreshold: Integer): Boolean;
var
  LPoint: TPoint;
begin
  FDragState := TDragState.None;
  FDragTarget := TRect.Create(AControl.ClientToScreen(Point(X, Y)));
  FDragTarget.Inflate(AThreshold);

  TGtkApp.Hook(DoDragEvents);
  try
    repeat
      try
        TGtkApp.ProcessMessages;
      except
        if Application.CaptureExceptions then
          Application.HandleException(AControl)
        else
          raise;
      end;
      if Application.Terminated or not AControl.Visible then
        Break;
      Application.Idle(True);
    until FDragState <> TDragState.None;
    Result := FDragState = TDragState.Started;
  finally
    TGtkApp.Unhook;
  end;
end;

class procedure TACLStartDragHelper.DoDragEvents(
  AType: TGdkEventType; AEvent: PGdkEvent; var AHandled: Boolean);
begin
  if FDragState = TDragState.None then
    case AType of
      GDK_MOTION_NOTIFY:
        if not FDragTarget.Contains(Mouse.CursorPos) then
          FDragState := TDragState.Started;
      GDK_2BUTTON_PRESS,
      GDK_3BUTTON_PRESS,
      GDK_BUTTON_RELEASE,
      GDK_TOUCH_END:
        FDragState := TDragState.Canceled;
    end;
end;

{ TGtkApp }

class constructor TGtkApp.Create;
begin
  FHooks := TList<TGtkEventCallback>.Create;
  FFreeNotifier := TACLComponentFreeNotifier.Create(nil);
  FFreeNotifier.OnFreeNotify := HandlerRemoving;
end;

class destructor TGtkApp.Destroy;
begin
  if FHandlerInit then
  begin
    FHandlerInit := False;
    gdk_event_handler_set(@gtk_main_do_event, nil, nil);
  end;
  FreeAndNil(FFreeNotifier);
  FreeAndNil(FHooks);
end;

class procedure TGtkApp.CallbackForPopupWindow(
  AType: TGdkEventType; AEvent: PGdkEvent; var AHandled: Boolean);
var
  LWidget: PGtkWidget;
  LWidgetOfGrabbedInputWnd: PGtkWidget;
begin
  case AType of
    GDK_KEY_PRESS, GDK_KEY_RELEASE:
      if FInputTarget <> nil then
      begin
        gtk_widget_event(FInputTarget, AEvent);
        AHandled := True;
        Exit;
      end;
  end;

  if IsInputEvent(AEvent) and (FGrabbedInputControl <> nil) then
  begin
    AHandled := True;
    LWidget := gtk_get_event_widget(AEvent);
    LWidgetOfGrabbedInputWnd := TGtk3Widget(FGrabbedInputControl.Handle).Widget;
    if not IsChild(LWidget, LWidgetOfGrabbedInputWnd) then
    begin
      LWidget := TGtk3Widget(FGrabbedInputControl.Handle).GetContainerWidget;
      TranslateCoords(LWidget, AEvent);
    end;
    gtk_widget_event(LWidget, AEvent);
  end;

  if IsLooseFocusEvent(AEvent) and (FGrabbedInputControl <> nil) then
  begin
    if Screen.ActiveCustomForm <> FGrabbedInputControl then
      FGrabbedInputControl.Perform(CM_CANCELMODE, 0, 0);
  end;
end;

class procedure TGtkApp.GrabInput(
  AControl: TWinControl; ACallback: TGtkEventCallback);
const
  GdkHookFlags = [GDK_POINTER_MOTION_MASK,
    GDK_BUTTON_PRESS_MASK, GDK_BUTTON_RELEASE_MASK,
    GDK_ENTER_NOTIFY_MASK, GDK_LEAVE_NOTIFY_MASK];
var
{$IFNDEF DEBUG_GRAB_INPUT}
  //LAttrs: TGdkWindowAttr;
  LGrabResult: TGdkGrabStatus;
{$ENDIF}
  LDevice: PGdkDevice;
  LWidget: PGtkWidget;
  LWindow: PGdkWindow;
begin
  if FGrabbedDevice <> nil then
    raise EInvalidOperation.Create('Gtk3: input is already grabbed');

{$IFDEF DEBUG_GRAB_INPUT}
  LDevice := nil;
  LWidget := nil;
  LWindow := nil;
{$ELSE}
  // AI: ref.to: gtkmenu.c, menu_grab_transfer_window_get
  //FillChar(LAttrs{%H-}, SizeOf(LAttrs), 0);
  //LAttrs.x := -100;
  //LAttrs.y := -100;
  //LAttrs.width := 10;
  //LAttrs.height := 10;
  //LAttrs.override_redirect := True;
  //LAttrs.window_type := GDK_WINDOW_TEMP;
  //LAttrs.wclass := GDK_INPUT_ONLY;

  LWidget := TGtk3Widget(AControl.Handle).Widget;
  // в таком ключе контекстные меню в скин-движке не реагируют на мышь
  //LWindow := gdk_screen_get_root_window(gtk_widget_get_screen(LWidget));
  //LWindow := gdk_window_new(LWindow, @LAttrs, [GDK_WA_X, GDK_WA_Y, GDK_WA_NOREDIR]);
  //gtk_widget_register_window(LWidget, LWindow);
  //gdk_window_show(LWindow);
  LWindow := LWidget^.window;

  // AI: ref.to: gtkmenu.c, gtk_menu_popup_internal
  LDevice := gtk_get_current_event_device;
  if LDevice = nil then
    LDevice := gdk_seat_get_pointer(gdk_display_get_default_seat(gtk_widget_get_display(LWidget)));
  if gdk_device_get_source(LDevice) = GDK_SOURCE_KEYBOARD then
    LDevice := gdk_device_get_associated_device(LDevice);

  // AI: ref.to: gtkmenu.c, popup_grab_on_window
  LGrabResult := gdk_seat_grab(gdk_device_get_seat(LDevice), LWindow,
    //#AI:
    // В FlyWM (Astra Linux) при захвате клавиатурного хука, top-level форма
    // в режиме StayOnTop проваливается на задний план.
    //
    // Поверхостный тест показал, что в принципе-то граббинг клавиатуры нам
    // и не нужен - мы перехватываем нужные события через SetInputRedirection
    GDK_SEAT_CAPABILITY_ALL_POINTING, True, nil, nil, nil, nil);
  if LGrabResult <> GDK_GRAB_SUCCESS then
  begin
    //gtk_widget_unregister_window(LWidget, LWindow);
    //gdk_window_destroy(LWindow);
    raise EInvalidOperation.CreateFmt('GTK3.Popup: unable to grap the pointer (%d)', [Ord(LGrabResult)]);
  end;
{$ENDIF}

  // если мы тут - все прошло ОК, инициализируем приёмник сообщений и перехватчик
  FGrabbedDevice := LDevice;
  FGrabbedInputControl := AControl;
  FGrabbedInputError := '';
  //FGrabbedInputWidget := LWidget;
  //FGrabbedInputWindow := LWindow;
  try
    FOldExceptionHandler := Application.OnException;
    Application.OnException := HandlerException;
    Hook(ACallback);
  except
    UngrabInput(FGrabbedInputControl);
    raise;
  end;
end;

class procedure TGtkApp.UngrabInput(AControl: TWinControl);
var
  LDisplay: PGdkDisplay;
begin
  if FGrabbedInputControl <> AControl then Exit;

  Unhook;
  FGrabbedInputControl := nil;
  SetInputRedirection(nil);
  Application.OnException := FOldExceptionHandler;

  try
    if FGrabbedDevice <> nil then
      gdk_seat_ungrab(gdk_device_get_seat(FGrabbedDevice));
    //if FGrabbedInputWindow <> nil then
    //begin
    //  gtk_widget_unregister_window(FGrabbedInputWidget, FGrabbedInputWindow);
    //  gdk_window_destroy(FGrabbedInputWindow);
    //end;
  finally
    FGrabbedDevice := nil;
    //FGrabbedInputWidget := nil;
    //FGrabbedInputWindow := nil;
  end;

  if FGrabbedInputError <> '' then
    raise Exception.Create(FGrabbedInputError);
end;

class function TGtkApp.IsGrabbedInputAborted: Boolean;
begin
  Result := FGrabbedInputError <> '';
end;

class function TGtkApp.IsInputEvent(AEvent: PGdkEvent): Boolean;
begin
  case AEvent.type_ of
    GDK_MOTION_NOTIFY,
    GDK_BUTTON_RELEASE,
    GDK_BUTTON_PRESS,
    GDK_2BUTTON_PRESS,
    GDK_3BUTTON_PRESS,
    GDK_KEY_PRESS,
    GDK_KEY_RELEASE,
    GDK_SCROLL:
      Exit(True);
  end;
  Result := False;
end;

class function TGtkApp.IsLooseFocusEvent(AEvent: PGdkEvent): Boolean;
var
  LWidget: TGtk3Widget;
begin
  Result := False;
  if AEvent^.type_ = GDK_WINDOW_STATE then
  begin
    LWidget := Gtk3WidgetFromGtkWidget(gtk_get_event_widget(AEvent));
    Result := (LWidget <> nil) and
     (GDK_WINDOW_STATE_FOCUSED in AEvent^.window_state.changed_mask) and not
     (GDK_WINDOW_STATE_FOCUSED in AEvent^.window_state.new_window_state);
  end;
end;

class procedure TGtkApp.Handler(event: PGdkEvent; data: gpointer); cdecl;
var
  LCallback: TGtkEventCallback;
  LHandled: Boolean;
begin
  if (FHooks <> nil) and (FHooks.Count > 0) then
  begin
    LHandled := False;
    LCallback := FHooks.Last;
    if Assigned(LCallback) then
      LCallback(event^.type_, event, LHandled);
    if LHandled then Exit;
  end;

  if (FInputTarget <> nil) and IsInputEvent(event) then
  begin
    TranslateCoords(FInputTarget, event);
    gtk_widget_event(FInputTarget, event);
    Exit;
  end;

  gtk_main_do_event(event);
end;

class procedure TGtkApp.HandlerException(Sender: TObject; Error: Exception);
begin
  FGrabbedInputError := Error.ToString;
end;

class procedure TGtkApp.HandlerInit;
begin
  if not FHandlerInit then
  begin
    FHandlerInit := True;
    gdk_event_handler_set(Handler, nil, HandlerOnDestroy);
  end;
end;

class procedure TGtkApp.HandlerOnDestroy(data: gpointer); cdecl;
begin
  FHandlerInit := False;
end;

class procedure TGtkApp.HandlerRemoving(Sender: TComponent);
begin
  if FInputTargetWnd = Sender then
    SetInputRedirection(nil);
end;

class procedure TGtkApp.Hook(ACallback: TGtkEventCallback);
begin
  FHooks.Add(ACallback);
  HandlerInit;
end;

class procedure TGtkApp.Unhook;
begin
  FHooks.Delete(FHooks.Count - 1);
end;

class procedure TGtkApp.Unhook(ACallback: TGtkEventCallback);
begin
  FHooks.Remove(ACallback);
end;

class procedure TGtkApp.ProcessMessages;
begin
  WidgetSet.AppProcessMessages;
end;

class procedure TGtkApp.SetInputRedirection(AControl: TWinControl);
begin
  if FInputTargetWnd <> nil then
  begin
    FInputTarget := nil;
    FInputTargetWnd.RemoveFreeNotification(FFreeNotifier);
    FInputTargetWnd := nil;
  end;
  if AControl <> nil then
  begin
    FInputTargetWnd := AControl;
    FInputTargetWnd.FreeNotification(FFreeNotifier);
    FInputTarget := TGtk3Widget(AControl.Handle).GetContainerWidget;
    if GTK3WidgetSet.IMContext <> nil then
    begin
      gtk_im_context_focus_out(Gtk3WidgetSet.IMContext);
      gtk_im_context_set_client_window(Gtk3WidgetSet.IMContext, nil);
      GTK3WidgetSet.IMTarget := nil;
    end;
  end;
  HandlerInit;
end;

class procedure TGtkApp.TranslateCoords(ATarget: PGtkWidget; AEvent: PGdkEvent);
var
  x1, y1, x2, y2: gint;
begin
  case AEvent.type_ of
    GDK_BUTTON_PRESS,
    GDK_BUTTON_RELEASE,
    GDK_MOTION_NOTIFY:
      begin
        if AEvent^.any.window <> ATarget^.window then // because of input-redirection
        begin
          x1 := 0; y1 := 0; x2 := 0; y2 := 0;
          ATarget^.window^.get_origin(@x1, @y1);
          AEvent^.any.window.get_origin(@x2, @y2);
          AEvent^.motion.x := AEvent^.motion.x + x2 - x1;
          AEvent^.motion.y := AEvent^.motion.y + y2 - y1;
          AEvent^.motion.x_root := AEvent^.motion.x_root + x2 - x1;
          AEvent^.motion.y_root := AEvent^.motion.y_root + y2 - y1;
          g_object_unref(AEvent^.any.window);
          AEvent^.any.window := ATarget^.window;
          g_object_ref(AEvent^.any.window);
        end;
        // mark motion data as untrusted, ref.to. TGtk3Widget.GtkEventMouseMove
        if AEvent.type_ = GDK_MOTION_NOTIFY then
          AEvent^.motion.is_hint := 1;
      end;
  end;
end;

{ TACLWSHintWindow }

class function TACLWSHintWindow.CreateHandle(
  const AWinControl: TWinControl; const AParams: TCreateParams): TLCLHandle;
begin
  Result := TLCLHandle(TGtk3HintWindow.Create(AWinControl, AParams));
end;

class procedure TACLWSHintWindow.SetRealPopupParent(
  const AForm, APopupParent: TCustomForm);
begin
  // to prevent incorrect drag-image & hint positioning if popup-parent is set
end;

{ TACLWSCustomControl }

class function TACLWSCustomControl.CreateHandle(
  const AControl: TWinControl;
  const AParams: TCreateParams): TLCLHandle;
begin
  Result := TLCLHandle(TACLGtk3CustomControl.Create(AControl, AParams));
end;

class function TACLWSCustomControl.GetText(
  const AWinControl: TWinControl; var AText: String): Boolean;
begin
  Result := False; // кастомные контролы не хранят текст на уровне Widget
end;

class procedure TACLWSCustomControl.SetBorderStyle(
  const AWinControl: TWinControl; const ABorderStyle: TBorderStyle);
begin
  TACLGtk3CustomControl(AWinControl.Handle).SetBorderStyle(ABorderStyle);
end;

class procedure TACLWSCustomControl.SetOpacity(
  const AWinControl: TWinControl; AOpacity: Byte);
var
  LWidget: PGtkWidget;
begin
  if AWinControl.HandleAllocated then
  begin
    LWidget := TGtk3Widget(AWinControl.Handle).Widget;
    //if Gtk3IsGtkWindow(LWidget) and (LWidget^.window <> nil) then
    //  LWidget^.window^.set_opacity(AOpacity / 255);
    //else same as in TGtk3Window.CreateWidget
      LWidget^.set_opacity(AOpacity / 255);
  end;
end;

{ TACLWSPopupControl }

class function TACLWSPopupControl.CreateHandle(
  const AWinControl: TWinControl;
  const AParams: TCreateParams): TLCLHandle;
begin
  if (AParams.Style and WS_POPUP) = 0 then
    Exit(inherited);
  Result := TLCLHandle(TACLGtk3PopupControl.Create(AWinControl, AParams));
end;

class procedure TACLWSPopupControl.ShowHide(const AWinControl: TWinControl);
var
  LWidget: TGtk3Widget;
  LWindow: PGtkWindow;
begin
  LWidget := TGtk3Widget(AWinControl.Handle);
  if (wtWindow in LWidget.WidgetType) and AWinControl.HandleObjectShouldBeVisible then
  begin
    ReleaseInputGrab;
    LWindow := PGtkWindow(LWidget.Widget);
    LWindow^.realize;
    // без вот этого вызова у нас будет флик фона на экран
    TACLWSForm.CheckAndFixGeometry(AWinControl);
    LWindow^.show_all;
    LWindow^.window^.set_events(GDK_ALL_EVENTS_MASK);
    LWindow^.present;
  end
  else
    inherited ShowHide(AWinControl);
end;

{ TACLWSForm }

function ModalFilter(xevent: PGdkXEvent; event: PGdkEvent; data: gpointer): TGdkFilterReturn; cdecl;
const
  X11_ButtonPress = 4;
  X11_ButtonRelease = 5;
begin
  // Только для X11-бэка!! В Wayland этот callback не вызывается.
  case PInteger(xevent)^ of
    // Несмотря на modal-lock, KDE позволяет свернуть приложение через кнопку на таскбаре.
    // Однако полноценно развернуть его обратно уже "не получится" - окно появляется,
    // но не перерисовывается до тех пор, пока модальная форма не будет закрыта.
    X11_ButtonPress, X11_ButtonRelease:
      Result := GDK_FILTER_REMOVE;
  else
    Result := GDK_FILTER_CONTINUE;
  end;
end;

class procedure TACLWSForm.BlockTransientWindow(AWindow: PGtkWindow; AState: Boolean);
var
  LTransient: PGtkWindow;
begin
  LTransient := AWindow^.transient_for;
  if (LTransient <> nil) and Gtk3IsGdkWindow(LTransient^.window) then
  begin
    if AState then
      gdk_window_add_filter(LTransient^.window, TGdkFilterFunc(@ModalFilter), AWindow)
    else
      gdk_window_remove_filter(LTransient^.window, TGdkFilterFunc(@ModalFilter), AWindow);
  end;
end;

class procedure TACLWSForm.CheckAndFixGeometry(ACtrl: TWinControl);
const
  WaitDelay: gulong = 4000;
  WaitLoops: integer = 4;
var
  I: integer;
  LWnd: PGdkWindow;
begin
  LWnd := TGtk3Widget(ACtrl.Handle).Widget^.window;
  LWnd^.move_resize(ACtrl.Left, ACtrl.Top, ACtrl.Width, ACtrl.Height);
  LWnd^.process_updates(True);

  //Give a little breath to WM.
  for I := 0 to WaitLoops - 1 do
  begin
    g_usleep(WaitDelay);
    // оригинал:
    //g_main_context_iteration(nil, false);

    // Arch Linux (Manjaro 26) на KDE.
    // При форсированом использовании X11 бэка посредством XWayland,
    // окна не показываются на экране при запуске приложения без следующего трюка.
    // Этот метод вызывается в нескольких местах - не просто так. Не убирать!
    while g_main_context_pending(nil) do
      g_main_context_iteration(nil, false);
    // Схожая проблема наблюдалась в Alt.Linux 11 на Gnome (тоже на XWayland), но
    // там это решение не сработало - см. TACLGtk3AdvancedWindow.SetBounds
  end;
end;

class function TACLWSForm.CreateHandle(
  const AWinControl: TWinControl;
  const AParams: TCreateParams): TLCLHandle;
var
  LAllocation: TGtkAllocation;
  LWindow: TGtk3Window;
begin
  if (csDesigning in AWinControl.ComponentState) then
    Exit(inherited);
  if (AParams.Style and WS_CHILD) <> 0 then
    Exit(TACLWSCustomControl.CreateHandle(AWinControl, AParams));

  LAllocation.x := AWinControl.Left;
  LAllocation.y := AWinControl.Top;
  LAllocation.width := AWinControl.Width;
  LAllocation.height := AWinControl.Height;

  LWindow := TACLGtk3AdvancedWindow.Create(AWinControl, AParams);
  LWindow.Widget^.set_allocation(@LAllocation);
  if Gtk3IsGtkWindow(LWindow.Widget) then
    Gtk3WidgetSet.AddWindow(PGtkWindow(LWindow.Widget));

  Result := TLCLHandle(LWindow);
end;

class function TACLWSForm.IsTopLevel(AForm: TCustomForm): Boolean;
begin
  // ref.to: TACLWSForm.CreateHandle
  Result := TGtk3Widget(AForm.Handle) is TGtk3Window;
end;

class procedure TACLWSForm.SetAlphaBlend(
  const ACustomForm: TCustomForm; const AlphaBlend: Boolean; const Alpha: Byte);
begin
  TACLWSCustomControl.SetOpacity(ACustomForm, IfThen(AlphaBlend, Alpha, 255));
end;

class procedure TACLWSForm.SetBorderIcons(
  const AForm: TCustomForm; const ABorderIcons: TBorderIcons);
begin
  if IsTopLevel(AForm) then
    inherited;
end;

class procedure TACLWSForm.SetFormStyle(
  const AForm: TCustomform; const AFormStyle, AOldFormStyle: TFormStyle);
var
  LForm: TACLCustomForm;
begin
  if Safe.Cast(AForm, TACLCustomForm, LForm) then
    TACLStayOnTopHelper.Refresh(LForm)
  else
    inherited;
end;

class procedure TACLWSForm.SetIcon(
  const AForm: TCustomForm; const Small, Big: HICON);
begin
  if IsTopLevel(AForm) then
    inherited SetIcon(AForm, Small, Big);
end;

class procedure TACLWSForm.SetRealPopupParent(const AForm, APopupParent: TCustomForm);
begin
  if IsTopLevel(AForm) then
    inherited SetRealPopupParent(AForm, GetParentForm(APopupParent));
end;

class procedure TACLWSForm.ShowHide(const AWinControl: TWinControl);

  procedure SetMandatoryTransientWindow(AForm: TCustomForm; AFormWidget: PGtkWindow);
  begin
    if TGtkApp.ActiveDialog <> nil then
      AFormWidget^.set_transient_for(TGtkApp.ActiveDialog)
    else
      SetRealPopupParent(AForm, Screen.ActiveCustomForm);
    if (AFormWidget^.transient_for = nil) then
      AFormWidget^.set_transient_for(GetActiveGtkWindow);
    if (AFormWidget^.transient_for = nil) and (AForm <> Application.MainForm) then
      SetRealPopupParent(AForm, Application.MainForm);
  end;

var
  LForm: TCustomForm absolute AWinControl;
  LWidget: TGtk3WidgetAccess;
  LWindow: PGtkWindow;
begin
  if not WSCheckHandleAllocated(AWinControl, 'ShowHide') then
    Exit;

  if LForm.Parent <> nil then
  begin
    TACLWSCustomControl.ShowHide(LForm);
    Exit;
  end;

  LWidget := TGtk3WidgetAccess(LForm.Handle);

  if not (wtWindow in LWidget.WidgetType) then
  begin
    inherited;
    Exit;
  end;

  LWindow := PGtkWindow(LWidget.Widget);
  if wtHintWindow in LWidget.WidgetType then
  begin
    SetRealPopupParent(LForm, Screen.ActiveCustomForm); //!!
    LWidget.Visible := AWinControl.HandleObjectShouldBeVisible;
    Exit;
  end;

  if LForm.HandleObjectShouldBeVisible then
  begin
    // LCL: use this if pure SetCapture(0) does not work under wayland (commented)
    // AIMP: DblClick -> ShowModal -> Modal form does not react on mouse
    if LWidget.FParams.ExStyle and WS_EX_NOACTIVATE = 0 then // hint, drag-image, etc
      ReleaseInputGrab;
    if LForm = Application.MainForm then
      LogEntry(acGeneralLogFileName, 'Main', 'WindowShow');

    if LForm.FormStyle in fsAllStayOnTop then
      LWindow^.set_keep_above(True);
    if fsModal in LForm.FormState then
    begin
      LWindow^.set_modal(True);
      LWindow^.window^.set_modal_hint(true);
      SetMandatoryTransientWindow(LForm, LWindow);
    end;
    LWindow^.realize;

    if LForm.BorderStyle = bsNone then
    begin
      if LWindow^.transient_for = nil then
      begin
        if LForm.PopupParent <> nil then
          SetRealPopupParent(LForm, LForm.PopupParent)
        else
          SetMandatoryTransientWindow(LForm, LWindow);
      end;
      if LWidget.Shape <> nil then
      begin
        TACLGtk3AdvancedWindow.SetAlphaExposing(LWidget);
        LWidget.SetWindowShape(LWidget.Shape, LWindow^.window);
      end;
    end;

    if not GTK3WidgetSet.IsWayland then
      CheckAndFixGeometry(LForm); // !!! Manjaro26 (X11)

    LWidget.BeginUpdate;
    try
      LWidget.Visible := True;
      if (fsModal in LForm.FormState) and (Application.ModalLevel > 0) then
        BlockTransientWindow(LWindow, True);
      SetAlphaBlend(LForm, LForm.AlphaBlend, LForm.AlphaBlendValue);
      CheckAndFixGeometry(LForm); //See issue #41412
      LWindow^.show_all;
      LWindow^.set_keep_above(LForm.FormStyle in fsAllStayOnTop); // !!! Astra 1.8
      LWindow^.window^.set_events(GDK_ALL_EVENTS_MASK);
      LWindow^.present;
     // LWindow^.set_interactive_debugging(true);
    finally
      LWidget.EndUpdate;
    end;
  end
  else // Hide
  begin
    LWidget.Visible := False;
    if LForm = Application.MainForm then
      LogEntry(acGeneralLogFileName, 'Main', 'WindowHide');
    if (fsModal in LForm.FormState) then
      BlockTransientWindow(LWindow, False);
    if (fsModal in LForm.FormState) or (LForm.BorderStyle = bsNone) then
      LWindow^.set_transient_for(nil);
  end;
end;

{ TACLWSScrollingControl }

class procedure TACLWSScrollingControl.DispatchNonClientMessage(
  AControl: TWinControl; var AMessage: TMessage);
begin
  // do nothing
end;

initialization
  InitGtk3;
end.
