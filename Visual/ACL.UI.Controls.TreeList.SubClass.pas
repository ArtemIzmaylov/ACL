////////////////////////////////////////////////////////////////////////////////
//
//  Project:   Artem's Controls Library aka ACL
//             v7.0
//
//  Purpose:   TreeList Core
//
//  Author:    Artem Izmaylov
//             © 2006-2026
//             www.aimp.ru
//
//  FPC:       OK
//
unit ACL.UI.Controls.TreeList.SubClass;

{$I ACL.Config.inc}

interface

uses
{$IFDEF FPC}
  LCLIntf,
  LCLType,
{$ELSE}
  {Winapi.}ActiveX,
  {Winapi.}Windows,
{$ENDIF}
  {Winapi.}Messages,
  // System
  {System.}Classes,
  {System.}Generics.Defaults,
  {System.}Generics.Collections,
  {System.}Math,
  {System.}Types,
  {System.}SysUtils,
  System.UITypes,
  // Vcl
  {Vcl.}ImgList,
  {Vcl.}Controls,
  {Vcl.}StdCtrls,
  {Vcl.}Graphics,
  {Vcl.}Forms,
  {Vcl.}Menus,
  // ACL
  ACL.Classes,
  ACL.Classes.Collections,
  ACL.FileFormats.INI,
  ACL.Geometry,
  ACL.Geometry.Utils,
  ACL.Graphics,
  ACL.Graphics.SkinImage,
  ACL.Math,
  ACL.Timers,
  ACL.Threading,
  ACL.Threading.Sorting,
  ACL.UI.Controls.Base,
  ACL.UI.Controls.BaseEditors,
  ACL.UI.Controls.Buttons,
  ACL.UI.Controls.CompoundControl.SubClass,
  ACL.UI.Controls.TextEdit,
  ACL.UI.Controls.TreeList.Options,
  ACL.UI.Controls.TreeList.Types,
  ACL.UI.DropSource,
  ACL.UI.DropTarget,
  ACL.UI.HintWindow,
  ACL.UI.ImageList,
  ACL.UI.Menus,
  ACL.UI.Resources,
  ACL.Utils.Common,
  ACL.Utils.DPIAware;

const
  // HitTest codes
  tlhtImage = cchtLast + 1;
  tlhtText = tlhtImage + 1;

  tlhtLast = tlhtText + 1;

type
  TACLTreeListSubClass = class;
  TACLTreeListColumnBarViewInfo = class;
  TACLTreeListColumnViewInfo = class;
  TACLTreeListContentCell = class;
  TACLTreeListContentCellViewInfo = class;
  TACLTreeListContentViewInfo = class;
  TACLTreeListDragAndDropController = class;
  TACLTreeListNodeViewInfo = class;

  TACLTreeListDropTargetInsertMode = (dtimBefore, dtimAfter, dtimInto);

  { TACLStyleTreeList }

  TACLStyleTreeList = class(TACLStyle)
  public const
    IndexColumnHeaderFont = 0;
    IndexGroupHeaderFont = 1;
  strict private
    function GetRowColorText(Enabled: Boolean): TColor;
  protected
    procedure InitializeResources; override;
  public
    procedure DrawBackground(ACanvas: TCanvas; const R: TRect; ABorders: TACLBorders);
    procedure DrawCheckMark(ACanvas: TCanvas; const R: TRect; AState: TACLButtonState; ACheckBoxState: TCheckBoxState);
    procedure DrawGridline(ACanvas: TCanvas; ARect: TRect; ASide: TACLBorder);
    procedure DrawGroupExpandButton(ACanvas: TCanvas; const R: TRect; AExpanded: Boolean);
    procedure DrawGroupHeader(ACanvas: TCanvas; const R: TRect; ABorders: TACLBorders = [mTop, mBottom]);
    procedure DrawHeader(ACanvas: TCanvas; const R: TRect; ABorders: TACLBorders);
    procedure DrawHeaderSortingArrow(ACanvas: TCanvas; const R: TRect; ADirection, AEnabled: Boolean);
    procedure DrawRowExpandButton(ACanvas: TCanvas; const R: TRect; AExpanded, ASelected: Boolean);
    //# Colors
    property RowColorsText[Enabled: Boolean]: TColor read GetRowColorText;
  published
    property CheckMark: TACLResourceTexture index 0 read GetTexture write SetTexture stored IsTextureStored;
    property BorderColor: TACLResourceColor index 0 read GetColor write SetColor stored IsColorStored;
    property BackgroundColor: TACLResourceColor index 1 read GetColor write SetColor stored IsColorStored;
    property BackgroundColorDisabled: TACLResourceColor index 2 read GetColor write SetColor stored IsColorStored; // used in scripts, don't remove
    property FocusRectColor: TACLResourceColor index 3 read GetColor write SetColor stored IsColorStored;
    property GridColor: TACLResourceColor index 4 read GetColor write SetColor stored IsColorStored;
    property IncSearchColor: TACLResourceColor index 5 read GetColor write SetColor stored IsColorStored;
    property IncSearchColorText: TACLResourceColor index 6 read GetColor write SetColor stored IsColorStored;
    property SelectionRectColor: TACLResourceColor index 7 read GetColor write SetColor stored IsColorStored;

    property ColumnHeader: TACLResourceTexture index 1 read GetTexture write SetTexture stored IsTextureStored;
    property ColumnHeaderFont: TACLResourceFont index IndexColumnHeaderFont read GetFont write SetFont stored IsFontStored;
    property ColumnHeaderSortingArrow: TACLResourceTexture index 2 read GetTexture write SetTexture stored IsTextureStored;

    property GroupHeaderColor: TACLResourceColor index 8 read GetColor write SetColor stored IsColorStored;
    property GroupHeaderColorBorder: TACLResourceColor index 9 read GetColor write SetColor stored IsColorStored;
    property GroupHeaderContentOffsets: TACLResourceMargins index 0 read GetMargins write SetMargins stored IsMarginsStored;
    property GroupHeaderExpandButton: TACLResourceTexture index 3 read GetTexture write SetTexture stored IsTextureStored;
    property GroupHeaderFont: TACLResourceFont index IndexGroupHeaderFont read GetFont write SetFont stored IsFontStored;

    property RowColor1: TACLResourceColor index 10 read GetColor write SetColor stored IsColorStored;
    property RowColor2: TACLResourceColor index 11 read GetColor write SetColor stored IsColorStored;
    property RowColorFocused: TACLResourceColor index 12 read GetColor write SetColor stored IsColorStored;
    property RowColorFocusedText: TACLResourceColor index 13 read GetColor write SetColor stored IsColorStored;
    property RowColorHovered: TACLResourceColor index 14 read GetColor write SetColor stored IsColorStored;
    property RowColorHoveredText: TACLResourceColor index 15 read GetColor write SetColor stored IsColorStored;
    property RowColorSelected: TACLResourceColor index 16 read GetColor write SetColor stored IsColorStored;
    property RowColorSelectedInactive: TACLResourceColor index 17 read GetColor write SetColor stored IsColorStored;
    property RowColorSelectedText: TACLResourceColor index 18 read GetColor write SetColor stored IsColorStored;
    property RowColorSelectedTextInactive: TACLResourceColor index 19 read GetColor write SetColor stored IsColorStored;
    property RowColorDisabledText: TACLResourceColor index 20 read GetColor write SetColor stored IsColorStored;
    property RowColorText: TACLResourceColor index 21 read GetColor write SetColor stored IsColorStored;
    property RowContentOffsets: TACLResourceMargins index 1 read GetMargins write SetMargins stored IsMarginsStored;
    property RowCornerRadius: TACLResourceInteger index 0 read GetInteger write SetInteger stored IsIntegerStored;
    property RowExpandButton: TACLResourceTexture index 4 read GetTexture write SetTexture stored IsTextureStored;
  end;

  { TACLTreeListCustomViewInfo }

  TACLTreeListCustomViewInfo = class(TACLCompoundControlCustomViewInfo)
  strict private
    function GetSubClass: TACLTreeListSubClass; inline;
  public
    property SubClass: TACLTreeListSubClass read GetSubClass;
  end;

  { TACLTreeListColumnViewInfo }

  TACLTreeListColumnViewInfo = class(TACLTreeListCustomViewInfo,
    IACLHotTrackObject,
    IACLDraggableObject)
  strict private
    FActualWidth: Integer;
    FCheckState: TCheckBoxState;
    FSortArrowIndexSize: TSize;

    function CanResize: Boolean;
    function GetCheckBoxState: TACLButtonState;
    function GetColumnBarViewInfo: TACLTreeListColumnBarViewInfo; inline;
    function GetIsFirst: Boolean;
    function GetIsLast: Boolean;
    function GetIsMultiColumnSorting: Boolean;
    function GetNodeViewInfo: TACLTreeListNodeViewInfo; inline;
    function GetOptionsColumns: TACLTreeListOptionsViewColumns; inline;
    function GetSortArrowIndexSize: TSize;
    procedure SetSortByIndex(AValue: Integer);
  protected
    FAbsoluteIndex: Integer;
    FBorders: TACLBorders;
    FBounds: TRect;
    FCheckBoxRect: TRect;
    FColumn: TACLTreeListColumn;
    FImageRect: TRect;
    FSortArrowIndexRect: TRect;
    FSortArrowRect: TRect;
    FSortByIndex: Integer;
    FTextRect: TRect;
    FVisibleIndex: Integer;

    procedure CalculateContentRects(R: TRect); virtual;
    procedure CalculateCheckBox(var R: TRect); virtual;
    procedure CalculateImageRect(var R: TRect; AHasText: Boolean); virtual;
    procedure CalculateSortArea(var R: TRect); virtual;
    procedure DoCalculate(AChanges: TIntegerSet); override;
    procedure DoDraw(ACanvas: TCanvas); override;
    procedure DoDrawSortMark(ACanvas: TCanvas); virtual;
    procedure InitializeActualWidth; virtual;
    // IACLHotTrackObject
    procedure OnHotTrack(Action: TACLHotTrackAction);
    // Properties
    property ColumnBarViewInfo: TACLTreeListColumnBarViewInfo read GetColumnBarViewInfo;
    property NodeViewInfo: TACLTreeListNodeViewInfo read GetNodeViewInfo;
    property OptionsColumns: TACLTreeListOptionsViewColumns read GetOptionsColumns;
  public
    constructor Create(ASubClass: TACLCompoundControlSubClass; AColumn: TACLTreeListColumn); reintroduce; virtual;
    function CalculateAutoWidth: Integer; virtual;
    function CalculateBestFit: Integer; virtual;
    function CalculateHitTest(const AInfo: TACLHitTestInfo): Boolean; override;
    // IACLDraggableObject
    function CreateDragObject(const AHitTest: TACLHitTestInfo): TACLCompoundControlDragObject;
    // Properties
    property AbsoluteIndex: Integer read FAbsoluteIndex;
    property ActualWidth: Integer read FActualWidth write FActualWidth;
    property Borders: TACLBorders read FBorders;
    property CheckBoxRect: TRect read FCheckBoxRect;
    property CheckBoxState: TACLButtonState read GetCheckBoxState;
    property CheckState: TCheckBoxState read FCheckState;
    property Column: TACLTreeListColumn read FColumn;
    property ImageRect: TRect read FImageRect;
    property SortArrowIndexRect: TRect read FSortArrowIndexRect;
    property SortArrowIndexSize: TSize read GetSortArrowIndexSize;
    property SortArrowRect: TRect read FSortArrowRect;
    property SortByIndex: Integer read FSortByIndex write SetSortByIndex;
    property TextRect: TRect read FTextRect;
    property VisibleIndex: Integer read FVisibleIndex;
    // Info
    property IsFirst: Boolean read GetIsFirst;
    property IsLast: Boolean read GetIsLast;
    property IsMultiColumnSorting: Boolean read GetIsMultiColumnSorting;
  end;

  { TACLTreeListColumnBarViewInfo }

  TACLTreeListColumnBarViewInfo = class(TACLCompoundControlContainerViewInfo)
  strict private
    function GetChild(Index: Integer): TACLTreeListColumnViewInfo; inline;
    function GetFreeSpaceArea: TRect;
    function GetResizableColumnsList: TList;
    function GetSubClass: TACLTreeListSubClass; inline;
  protected
    function AddColumnCell(AColumn: TACLTreeListColumn): TACLTreeListColumnViewInfo;
    function CreateColumnViewInfo(AColumn: TACLTreeListColumn): TACLTreeListColumnViewInfo; virtual;
    // Calculate
    function CalculateAutoHeight: Integer; virtual;
    procedure CalculateAutoWidth(const R: TRect); virtual;
    procedure CalculateChildren(R: TRect; const AChanges: TIntegerSet); virtual;
    procedure DoCalculate(AChanges: TIntegerSet); override;
    procedure DoDraw(ACanvas: TCanvas); override;
    procedure RecreateSubCells; override;
    // Properties
    property FreeSpaceArea: TRect read GetFreeSpaceArea;
  public
    function GetColumnViewInfo(AColumn: TACLTreeListColumn; out AViewInfo: TACLTreeListColumnViewInfo): Boolean;
    function MeasureHeight: Integer; virtual;
    function MeasureWidth: Integer; virtual;
    // Properties
    property Children[Index: Integer]: TACLTreeListColumnViewInfo read GetChild;
    property SubClass: TACLTreeListSubClass read GetSubClass;
  end;

  { TACLTreeListNodeCustomDraw }

  TACLTreeListNodeCustomDrawData = record
    Bounds: TRect;
    Column: TACLTreeListColumn;
    ColumnViewInfo: TACLTreeListColumnViewInfo;
    Node: TACLTreeListNode;
    NodeViewInfo: TACLTreeListNodeViewInfo;
    ImageIndex: Integer;
    Images: TCustomImageList;
    Value: string;
    ValueAlignment: TAlignment;
    ValueIndex: Integer;
    procedure Init;
  end;

  { TACLTreeListContentCell }

  TACLTreeListContentCell = class(TACLCompoundControlBaseContentCell, IACLHotTrackObject)
  protected
    // IACLHotTrackObject
    procedure OnHotTrack(Action: TACLHotTrackAction);
  end;

  { TACLTreeListContentCellViewInfo }

  TACLTreeListContentCellViewInfo = class(TACLCompoundControlBaseCheckableContentCellViewInfo)
  strict private
    FOwner: TACLTreeListContentViewInfo;
    FSubClass: TACLTreeListSubClass;
  protected
    function GetFocusRectColor: TColor; override;
  public
    constructor Create(AOwner: TACLTreeListContentViewInfo);
    function IsFocused: Boolean;
    //# Properties
    property Owner: TACLTreeListContentViewInfo read FOwner;
    property SubClass: TACLTreeListSubClass read FSubClass;
  end;

  { TACLTreeListGroupViewInfo }

  TACLTreeListGroupViewInfo = class(TACLTreeListContentCellViewInfo, IACLDraggableObject)
  strict private
    function GetCheckBoxState: TACLButtonState;
    function GetGroup: TACLTreeListGroup; inline;
  protected
    FFocusRect: TRect;
    FHasHorzSeparators: Boolean;
    FIndentBetweenElements: Integer;
    FModernView: Boolean;
    FTextRect: TRect;

    procedure CalculateCheckBox(var R: TRect); virtual;
    procedure CalculateExpandButton(var R: TRect); virtual;
    procedure DoDraw(ACanvas: TCanvas); override;
    function GetContentOffsets: TRect; virtual;
    function GetFocusRect: TRect; override;
    function GetFocusRectColor: TColor; override;
    function HasFocusRect: Boolean; override;
    function StartFromEven: Boolean; virtual;

    // IACLDraggableObject
    function CreateDragObject(const AInfo: TACLHitTestInfo): TACLCompoundControlDragObject;
  public
    procedure Calculate(AWidth, AHeight: Integer); override;
    function CalculateAutoHeight: Integer; virtual;
    procedure Initialize(AData: TObject); override;
    //# Properties
    property CheckBoxState: TACLButtonState read GetCheckBoxState;
    property Group: TACLTreeListGroup read GetGroup;
    property TextRect: TRect read FTextRect;
  end;

  { TACLTreeListNodeViewInfo }

  TACLTreeListNodeViewInfo = class(TACLTreeListContentCellViewInfo, IACLDraggableObject)
  strict private
    function GetCellColumnViewInfo(Index: Integer): TACLTreeListColumnViewInfo;
    function GetCellCount: Integer;
    function GetCellRect(AIndex: Integer): TRect; overload;
    function GetCellRect(AViewInfo: TACLTreeListColumnViewInfo): TRect; overload;
    function GetCheckBoxState: TACLButtonState;
    function GetColumnBarViewInfo: TACLTreeListColumnBarViewInfo; inline;
    function GetColumnForViewInfo(AColumnViewInfo: TACLTreeListColumnViewInfo): TACLTreeListColumn; inline;
    function GetNode: TACLTreeListNode; inline;
    function GetOptionsNodes: TACLTreeListOptionsViewNodes; inline;

    function PlaceLeftAlignedElement(const ASize: TSize; AVisible: Boolean): TRect;
    procedure SetLevel(AValue: Integer);
  protected
    FAltBackground: Boolean;
    FHasHorzSeparators: Boolean;
    FHasVertSeparators: Boolean;
    FImageRect: TRect;
    FLevel: Integer;
    FTextExtends: array[Boolean] of TRect;

    procedure CalculateCheckBoxRect; virtual;
    procedure CalculateExpandButtonRect; virtual;
    procedure CalculateImageRect; virtual;
    procedure CalculateHitTest(
      const APoint, AOrigin: TPoint; AInfo: TACLHitTestInfo); override;
    procedure CalculateHitTestSubPart(
      const APoint, AOrigin: TPoint; AInfo: TACLHitTestInfo;
      const ACellRect: TRect; AColumn: TACLTreeListColumnViewInfo); virtual;
    function GetBottomSeparatorRect: TRect; inline;
    function GetCellTextExtends(AColumn: TACLTreeListColumnViewInfo): TRect; virtual;
    function GetContentOffsets: TRect; virtual;
    function GetFocusRect: TRect; override;
    function GetImageSize: TSize; virtual;
    function HasFocusRect: Boolean; override;
    function IsCheckBoxEnabled: Boolean; override;

    function DoCustomDraw(ACanvas: TCanvas): Boolean;
    procedure DoDraw(ACanvas: TCanvas); override;
    procedure DoDrawCell(ACanvas: TCanvas; const R: TRect;
      AColumnViewInfo: TACLTreeListColumnViewInfo);
    procedure DoDrawCellContent(ACanvas: TCanvas; const R: TRect;
      AColumnViewInfo: TACLTreeListColumnViewInfo); virtual;
    procedure DoDrawCellImage(ACanvas: TCanvas;
      const AData: TACLTreeListNodeCustomDrawData;
      const ABounds: TRect); virtual;
    procedure DoDrawCellValue(ACanvas: TCanvas;
      var AData: TACLTreeListNodeCustomDrawData); virtual;

    // IACLDraggableObject
    function CreateDragObject(const AHitTestInfo: TACLHitTestInfo): TACLCompoundControlDragObject;

    property CheckBoxState: TACLButtonState read GetCheckBoxState;
    property ColumnBarViewInfo: TACLTreeListColumnBarViewInfo read GetColumnBarViewInfo;
    property Level: Integer read FLevel write SetLevel;
    property Node: TACLTreeListNode read GetNode;
  public
    procedure Calculate(AWidth, AHeight: Integer); override;
    function CalculateAutoHeight: Integer; virtual;
    function CalculateCellAutoWidth(ACanvas: TCanvas; ANode: TACLTreeListNode;
      AColumnIndex: Integer; AColumnViewInfo: TACLTreeListColumnViewInfo = nil): Integer; overload; virtual;
    function CalculateCellAutoWidth(ANode: TACLTreeListNode;
      AColumn: TACLTreeListColumn): Integer; overload;
    function CalculateCellAutoWidth(ANodes: TACLTreeListNodeList;
      AColumn: TACLTreeListColumn): Integer; overload;
    function CalculateCellAutoWidth(ANodes: TACLTreeListNodeList; AColumnIndex: Integer;
      AColumnViewInfo: TACLTreeListColumnViewInfo = nil): Integer; overload;
    procedure Initialize(AData: TObject); override;
    procedure Initialize(AData: TObject; AHeight, AFlags: Integer); override;
    function MeasureHeight: Integer; override;
    // Properties
    property CellColumnViewInfo[Index: Integer]: TACLTreeListColumnViewInfo read GetCellColumnViewInfo;
    property CellCount: Integer read GetCellCount;
    property CellRect[Index: Integer]: TRect read GetCellRect;
    property CellTextExtends[AColumn: TACLTreeListColumnViewInfo]: TRect read GetCellTextExtends;
    property HasHorzSeparators: Boolean read FHasHorzSeparators;
    property HasVertSeparators: Boolean read FHasVertSeparators;
    property ImageRect: TRect read FImageRect;
    property OptionsNodes: TACLTreeListOptionsViewNodes read GetOptionsNodes;
  end;

  { TACLTreeListDropTargetViewInfo }

  TACLTreeListDropTargetViewInfo = class
  strict private
    FOwner: TACLTreeListContentViewInfo;
    function GetDragAndDropController: TACLTreeListDragAndDropController;
  protected
    FBounds: TRect;
    procedure CalculateBounds(const ACellBounds: TRect); virtual;
    function MeasureHeight: Integer; virtual;
  public
    constructor Create(AOwner: TACLTreeListContentViewInfo);
    procedure Calculate; virtual;
    procedure Draw(ACanvas: TCanvas); virtual;
    procedure Invalidate;
    // Properties
    property Bounds: TRect read FBounds;
    property DragAndDropController: TACLTreeListDragAndDropController read GetDragAndDropController;
    property Owner: TACLTreeListContentViewInfo read FOwner;
  end;

  { TACLTreeListContentViewInfo }

  TACLTreeListContentViewInfo = class(TACLCompoundControlScrollContainerViewInfo,
    IACLDraggableObject,
    IACLCompoundControlSubClassContent)
  strict private
    FAbsoluteVisibleNodes: TACLTreeListNodeList;
    FColumnBarViewInfo: TACLTreeListColumnBarViewInfo;
    FDropTargetViewInfo: TACLTreeListDropTargetViewInfo;
    FGroupViewInfo: TACLTreeListGroupViewInfo;
    FLockViewItemsPlacement: Integer;
    FMeasuredGroupHeight: Integer;
    FMeasuredNodeHeight: Integer;
    FNodeViewInfo: TACLTreeListNodeViewInfo;
    FSelectionRect: TRect;
    FViewItems: TACLCompoundControlContentCellList;

    function GetFirstVisibleNode: TACLTreeListNode;
    function GetLastVisibleNode: TACLTreeListNode;
    function GetOptionsBehavior: TACLTreeListOptionsBehavior;
    function GetOptionsView: TACLTreeListOptionsView; inline;
    function GetSubClass: TACLTreeListSubClass; inline;
    procedure SetSelectionRect(const AValue: TRect);
  protected
    FHasSubLevels: Boolean;

    // Calculation
    procedure CalculateContentCellViewInfo; virtual;
    procedure CalculateContentLayout; override;
    function CalculateHasSubLevels: Boolean; virtual;
    procedure CalculateSubCells(const AChanges: TIntegerSet); override;
    procedure CalculateViewItemsPlace; virtual;
    procedure DoCalculate(AChanges: TIntegerSet); override;
    function GetColumnBarBounds: TRect; virtual;
    function GetLevelIndent: Integer;
    function MeasureContentWidth: Integer; virtual;

    // SubCells ViewInfos
    function CreateColumnBarViewInfo: TACLTreeListColumnBarViewInfo; virtual;
    function CreateDropTargetViewInfo: TACLTreeListDropTargetViewInfo; virtual;
    function CreateGroupViewInfo: TACLTreeListGroupViewInfo; virtual;
    function CreateNodeViewInfo: TACLTreeListNodeViewInfo; virtual;
    function CreateViewItems: TACLCompoundControlContentCellList; virtual;

    function GetLineDownOffset: Integer; virtual;
    function GetLineUpOffset: Integer; virtual;
    function GetScrollInfo(AKind: TScrollBarKind; out AInfo: TACLScrollInfo): Boolean; override;
    procedure PopulateViewItems(ANode: TACLTreeListNode); virtual;
    procedure RecreateSubCells; override;

    // IACLDraggableObject
    function CreateDragObject(const AHitTestInfo: TACLHitTestInfo): TACLCompoundControlDragObject; virtual;

    // IACLTreeListSubClassContent
    function GetContentWidth: Integer;
    function GetViewItemsArea: TRect;
    function GetViewItemsOrigin: TPoint;

    // Drawing
    procedure DoDrawCells(ACanvas: TCanvas); override;
    procedure DoDrawCellsCore(ACanvas: TCanvas); virtual;
  public
    constructor Create(AOwner: TACLCompoundControlSubClass); override;
    destructor Destroy; override;
    function CalculateHitTest(const AInfo: TACLHitTestInfo): Boolean; override;
    function CalculateScrollDelta(AObject: TObject; AMode: TACLScrollToMode;
      out ADelta: TPoint; AColumn: TACLTreeListColumn = nil): Boolean;
    function CalculateScrollDeltaCore(ACell: TACLCompoundControlBaseContentCell;
      AMode: TACLScrollToMode; const AArea: TRect;
      AColumn: TACLTreeListColumnViewInfo = nil): TPoint; virtual;
    function IsObjectVisible(AObject: TObject; AColumn: TACLTreeListColumn = nil): Boolean;
    procedure ScrollByLines(ALines: Integer; ADirection: TACLMouseWheelDirection);
    procedure LockViewItemsPlacement;
    procedure UnlockViewItemsPlacement;
    // Actual Heights
    function GetActualColumnBarHeight: Integer; virtual;
    function GetActualGroupHeight: Integer; virtual;
    function GetActualNodeHeight: Integer; virtual;
    // ViewInfo
    property ColumnBarViewInfo: TACLTreeListColumnBarViewInfo read FColumnBarViewInfo;
    property DropTargetViewInfo: TACLTreeListDropTargetViewInfo read FDropTargetViewInfo;
    property GroupViewInfo: TACLTreeListGroupViewInfo read FGroupViewInfo;
    property NodeViewInfo: TACLTreeListNodeViewInfo read FNodeViewInfo;
    // DataRange
    property AbsoluteVisibleNodes: TACLTreeListNodeList read FAbsoluteVisibleNodes;
    property FirstVisibleNode: TACLTreeListNode read GetFirstVisibleNode;
    property HasSubLevels: Boolean read FHasSubLevels;
    property LastVisibleNode: TACLTreeListNode read GetLastVisibleNode;
    property SelectionRect: TRect read FSelectionRect write SetSelectionRect;
    property ViewItems: TACLCompoundControlContentCellList read FViewItems;
    property ViewItemsArea: TRect read GetViewItemsArea;
    property ViewItemsOrigin: TPoint read GetViewItemsOrigin;
    // Options
    property OptionsBehavior: TACLTreeListOptionsBehavior read GetOptionsBehavior;
    property OptionsView: TACLTreeListOptionsView read GetOptionsView;
    property SubClass: TACLTreeListSubClass read GetSubClass;
  end;

  { TACLTreeListViewInfo }

  TACLTreeListViewInfo = class(TACLTreeListCustomViewInfo)
  strict private
    FContent: TACLTreeListContentViewInfo;

    function GetBorders: TACLBorders;
    function GetBorderWidths: TRect;
  protected
    function CreateContent: TACLTreeListContentViewInfo; virtual;
    procedure DoCalculate(AChanges: TIntegerSet); override;
    procedure DoDraw(ACanvas: TCanvas); override;
    function GetContentBounds: TRect; virtual;
  public
    constructor Create(AOwner: TACLCompoundControlSubClass); override;
    destructor Destroy; override;
    function CalculateHitTest(const AInfo: TACLHitTestInfo): Boolean; override;
    // Properties
    property Borders: TACLBorders read GetBorders;
    property BorderWidths: TRect read GetBorderWidths;
    property Content: TACLTreeListContentViewInfo read FContent;
  end;

  { TACLTreeListHitTest }

  TACLTreeListHitTest = class(TACLHitTestInfo)
  strict private
    function GetColumn: TACLTreeListColumn;
    function GetColumnViewInfo: TACLTreeListColumnViewInfo;
    function GetGroup: TACLTreeListGroup;
    function GetHitAtColumn: Boolean;
    function GetHitAtColumnBar: Boolean;
    function GetHitAtContentArea: Boolean;
    function GetHitAtGroup: Boolean;
    function GetHitAtNode: Boolean;
    function GetNode: TACLTreeListNode;
    procedure SetColumn(const Value: TACLTreeListColumn);
    procedure SetColumnViewInfo(AViewInfo: TACLTreeListColumnViewInfo);
  public
    function HasAction: Boolean; virtual;

    property HitAtColumn: Boolean read GetHitAtColumn;
    property HitAtColumnBar: Boolean read GetHitAtColumnBar;
    property HitAtContentArea: Boolean read GetHitAtContentArea;
    property HitAtGroup: Boolean read GetHitAtGroup;
    property HitAtNode: Boolean read GetHitAtNode;

    property Column: TACLTreeListColumn read GetColumn write SetColumn;
    property ColumnViewInfo: TACLTreeListColumnViewInfo read GetColumnViewInfo write SetColumnViewInfo;
    property Group: TACLTreeListGroup read GetGroup;
    property Node: TACLTreeListNode read GetNode;

    property IsImage: Boolean index tlhtImage read GetFlag write SetFlag;
    property IsText: Boolean index tlhtText read GetFlag write SetFlag;
  end;

  { TACLTreeListEditingController }

  TACLTreeListEditingController = class(TACLCompoundControlPersistent)
  strict private type
    TDelayedStartData = TPair<TACLTreeListNode, TACLTreeListColumn>;
  strict private
    FApplyOnClose: Boolean;
    FDelayedStart: TACLTimer;
    FDelayedStartData: TDelayedStartData;
    FEdit: TComponent;
    FEditIntf: IACLInplaceControl;
    FLockCount: Integer;
    FParams: TACLInplaceInfo;

    procedure InitializeParams(ANode: TACLTreeListNode; AColumn: TACLTreeListColumn = nil);
    function GetContentViewInfo: TACLTreeListContentViewInfo; inline;
    function GetSubClass: TACLTreeListSubClass; inline;
    function GetValue: string;
    procedure SetValue(const AValue: string);
  protected
    procedure Close(AChanges: TIntegerSet = []; AAccepted: Boolean = False);
    procedure HandlerApply(Sender: TObject); overload;
    procedure HandlerApply(Sender: TObject; AChanges: TIntegerSet); overload; virtual;
    procedure HandlerCancel(Sender: TObject); virtual;
    procedure HandlerDelayedStart(Sender: TObject);
    procedure HandlerKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState); virtual;
    procedure ProcessChanges(AChanges: TIntegerSet = []);
    //# Properties
    property ContentViewInfo: TACLTreeListContentViewInfo read GetContentViewInfo;
    property Value: string read GetValue write SetValue;
  public
    destructor Destroy; override;
    //# States
    function IsEditing: Boolean; overload;
    function IsEditing(AItemIndex, AColumnIndex: Integer): Boolean; overload;
    function IsEditing(ANode: TACLTreeListNode; AColumn: TACLTreeListColumn = nil): Boolean; overload;
    function IsLocked: Boolean;
    function IsModified: Boolean;
    //# Actions
    procedure Apply;
    procedure Cancel;
    procedure Start(ANode: TACLTreeListNode;
      AColumn: TACLTreeListColumn = nil; ADelayed: Boolean = False);
    //# Properties
    property ApplyOnClose: Boolean read FApplyOnClose write FApplyOnClose;
    property ColumnIndex: Integer read FParams.ColumnIndex;
    property Edit: TComponent read FEdit;
    property EditIntf: IACLInplaceControl read FEditIntf;
    property RowIndex: Integer read FParams.RowIndex;
    property SubClass: TACLTreeListSubClass read GetSubClass;
  end;

  { TACLTreeListDragAndDropController }

  TACLTreeListDragAndDropController = class(TACLCompoundControlDragAndDropController)
  strict private
    FDropTarget: TACLDropTarget;
    FDropTargetObject: TObject;
    FDropTargetObjectInsertMode: TACLTreeListDropTargetInsertMode;

    function GetDropTargetViewInfo: TACLTreeListDropTargetViewInfo;
    function GetSubClass: TACLTreeListSubClass;
  protected
    function CreateDefaultDropTarget: TACLDropTarget; override;
    procedure DoBeforeDragStarted; override;
    procedure Removing(AObject: TObject);
  public
    destructor Destroy; override;
    procedure ProcessChanges(AChanges: TIntegerSet); override;
    function UpdateDropInfo(AObject: TObject; AMode: TACLTreeListDropTargetInsertMode): Boolean;
    //# Properties
    property DropTargetObject: TObject read FDropTargetObject;
    property DropTargetObjectInsertMode: TACLTreeListDropTargetInsertMode read FDropTargetObjectInsertMode;
    property DropTargetViewInfo: TACLTreeListDropTargetViewInfo read GetDropTargetViewInfo;
    property SubClass: TACLTreeListSubClass read GetSubClass;
  end;

  { TACLTreeListSortByList }

  TACLTreeListSortByList = class(TACLTreeListColumnList)
  protected
    procedure Notify(const Item: TACLTreeListColumn; Action: TCollectionNotification); override;
  end;

  { TACLTreeListSorter }

  TACLTreeListSorter = class(TACLUnknownObject)
  strict private
    FGroupBy: TACLTreeListColumnList;
    FSortBy: TACLTreeListSortByList;
    FSubClass: TACLTreeListSubClass;

    function GetGroups: TACLTreeListGroups; inline;
    function GetRootNode: TACLTreeListNode; inline;
  protected
    // Groupping
    function GetGroupName(ANode: TACLTreeListNode): string;
    function IsCustomGroupping: Boolean;
    function IsGroupMode: Boolean;
    procedure ReorderNodesByGroupsPosition;
    procedure UpdateGroups;
    procedure UpdateGroupsLinksOrder;

    // Sorting
    function AreSortingParametersDefined: Boolean; virtual;
    function Compare(const ALeft, ARight: TACLTreeListNode): Integer; virtual;
    function IsCustomSorting: Boolean;
    procedure SortNodes(ANodeList: TACLTreeListNodeList);

    property Groups: TACLTreeListGroups read GetGroups;
    property RootNode: TACLTreeListNode read GetRootNode;
    property SubClass: TACLTreeListSubClass read FSubClass;
  public
    constructor Create(ASubClass: TACLTreeListSubClass);
    destructor Destroy; override;
    function IsGroupedByColumn(AColumnIndex: Integer): Boolean; virtual;
    function IsSortedByColumn(AColumnIndex: Integer): Boolean; virtual;
    procedure Sort(ARegroup: Boolean);

    class function CompareByColumn(const ALeft, ARight: TACLTreeListNode;
      AColumn: TACLTreeListColumn): Integer; overload; virtual;
    class function CompareByColumn(const ALeft, ARight: TACLTreeListNode;
      AColumnIndex: Integer; ACompareMode: TACLTreeListCompareMode;
      ASortDirection: TACLSortDirection): Integer; overload; virtual;

    property GroupBy: TACLTreeListColumnList read FGroupBy;
    property SortBy: TACLTreeListSortByList read FSortBy;
  end;

  { TACLTreeListDropTarget }

  TACLTreeListDropTargetClass = class of TACLTreeListDropTarget;
  TACLTreeListDropTarget = class(TACLDropTarget)
  strict private
    FAutoExpandTimer: TACLTimer;
    FSubClass: TACLTreeListSubClass;

    procedure AutoExpandTimerHandler(Sender: TObject);
    function GetContentViewInfo: TACLTreeListContentViewInfo;
    function GetDragAndDropController: TACLTreeListDragAndDropController;
    function GetHitTest: TACLTreeListHitTest;
    function GetNodeViewInfo: TACLTreeListNodeViewInfo;
  protected
    function CalculateDropTarget(var AObject: TObject;
      var AMode: TACLTreeListDropTargetInsertMode): Boolean; virtual;
    function CanChangeNodeLevel: Boolean; virtual;
    function GetTargetClientRect: TRect; override;
    function ScreenToClient(const P: TPoint): TPoint; override;
    // Events
    procedure DoDrop(Shift: TShiftState; const ScreenPoint: TPoint; Action: TACLDropAction); override; final;
    procedure DoDropCore(Action: TACLDropAction); virtual;
    procedure DoEnter; override;
    procedure DoLeave; override;
    procedure DoOver(Shift: TShiftState; const ScreenPoint: TPoint;
      var Hint: string; var Allow: Boolean; var Action: TACLDropAction); override;
    procedure DoScroll(ALines: Integer; ADirection: TACLMouseWheelDirection; const P: TPoint); override;
  public
    constructor Create(ASubClass: TACLTreeListSubClass); reintroduce; virtual;
    destructor Destroy; override;
    //# Properties
    property AutoExpandTimer: TACLTimer read FAutoExpandTimer;
    property ContentViewInfo: TACLTreeListContentViewInfo read GetContentViewInfo;
    property DragAndDropController: TACLTreeListDragAndDropController read GetDragAndDropController;
    property HitTest: TACLTreeListHitTest read GetHitTest;
    property NodeViewInfo: TACLTreeListNodeViewInfo read GetNodeViewInfo;
    property SubClass: TACLTreeListSubClass read FSubClass;
  end;

  { TACLTreeListCustomDragSortingDropTarget }

  TACLTreeListCustomDragSortingDropTarget = class(TACLTreeListDropTarget)
  protected
    procedure DoDropObjects; overload; virtual; abstract;
    procedure DoDropCore(Action: TACLDropAction); override;
  end;

  { TACLTreeListGroupDragSortingDropTarget }

  TACLTreeListGroupDragSortingDropTarget = class(TACLTreeListCustomDragSortingDropTarget)
  strict private
    FSelection: TACLListOf<TACLTreeListGroup>;

    procedure PopulateSelection;
  protected
    function CalculateDropTarget(var AObject: TObject;
      var AMode: TACLTreeListDropTargetInsertMode): Boolean; override;
    procedure DoDropObjects; override;
  public
    constructor Create(ASubClass: TACLTreeListSubClass); override;
    destructor Destroy; override;
    //# Properties
    property Selection: TACLListOf<TACLTreeListGroup> read FSelection;
  end;

  { TACLTreeListNodeDragSortingDropTarget }

  TACLTreeListNodeDragSortingDropTarget = class(TACLTreeListCustomDragSortingDropTarget)
  strict private
    FSelectedGroup: TACLTreeListGroup;
    FSelectedLevel: TACLTreeListNode;
    FSelection: TACLTreeListNodeList;

    procedure PopulateSelection;
  protected
    function CanChangeNodeLevel: Boolean; override;
    function CalculateDropTarget(var AObject: TObject;
      var AMode: TACLTreeListDropTargetInsertMode): Boolean; override;
    function DoDragSortingDrop(ANode: TACLTreeListNode;
      AMode: TACLTreeListDropTargetInsertMode): Boolean;
    procedure DoDropObjects; override;
  public
    constructor Create(ASubClass: TACLTreeListSubClass); override;
    destructor Destroy; override;
    //# Properties
    property SelectedGroup: TACLTreeListGroup read FSelectedGroup write FSelectedGroup;
    property SelectedLevel: TACLTreeListNode read FSelectedLevel write FSelectedLevel;
    property Selection: TACLTreeListNodeList read FSelection;
  end;

  { TACLTreeListCustomDragSortingObject }

  TACLTreeListCustomDragSortingObject = class(TACLCompoundControlDragObject,
    IACLDropSourceOperation)
  strict private
    FDropAllowed: Boolean;
    FInternalDropTarget: TACLTreeListNodeDragSortingDropTarget;
    function GetHitTest: TACLTreeListHitTest;
    function GetSubClass: TACLTreeListSubClass;
  protected
    function GetDropTargetClass: TACLTreeListDropTargetClass; virtual;
    // IACLDropSourceOperation
    procedure DropSourceBegin;
    procedure DropSourceEnd(AActions: TACLDropSourceActions; AShiftState: TShiftState);
  public
    procedure DragFinished(ACanceled: Boolean); override;
    procedure DragMove(const P: TPoint; var ADeltaX, ADeltaY: Integer); override;
    function DragStart: Boolean; override;
    //# Properties
    property HitTest: TACLTreeListHitTest read GetHitTest;
    property SubClass: TACLTreeListSubClass read GetSubClass;
  end;

  { TACLTreeListColumnCustomDragObject }

  TACLTreeListColumnCustomDragObject = class(TACLCompoundControlDragObject)
  strict private
    FColumn: TACLTreeListColumn;
    FColumnViewInfo: TACLTreeListColumnViewInfo;
    FSubClass: TACLTreeListSubClass;
    function GetColumnBarViewInfo: TACLTreeListColumnBarViewInfo;
  public
    constructor Create(AColumnViewInfo: TACLTreeListColumnViewInfo); virtual;
    //# Properties
    property Column: TACLTreeListColumn read FColumn;
    property ColumnBarViewInfo: TACLTreeListColumnBarViewInfo read GetColumnBarViewInfo;
    property ColumnViewInfo: TACLTreeListColumnViewInfo read FColumnViewInfo;
    property SubClass: TACLTreeListSubClass read FSubClass;
  end;

  { TACLTreeListColumnDragMoveObject }

  TACLTreeListColumnDragMoveObject = class(TACLTreeListColumnCustomDragObject)
  strict private
    FHighlightBounds: TRect;
    procedure UpdateHighlight; overload;
    procedure UpdateHighlight(const R: TRect); overload;
  protected
    procedure DoAutoScroll(ADirection: TAlign); override;
  public
    function DragStart: Boolean; override;
    procedure DragMove(const P: TPoint; var ADeltaX, ADeltaY: Integer); override;
    procedure DragFinished(ACanceled: Boolean); override;
    procedure Draw(ACanvas: TCanvas); override;
  end;

  { TACLTreeListColumnDragResizeObject }

  TACLTreeListColumnDragResizeObject = class(TACLTreeListColumnCustomDragObject)
  strict private
    procedure DragMoveAutoWidthColumns(const P: TPoint; var ADeltaX, ADeltaY: Integer);
  public
    procedure DragMove(const P: TPoint; var ADeltaX, ADeltaY: Integer); override;
    function DragStart: Boolean; override;
  end;

  { TACLTreeListGroupDragObject }

  TACLTreeListGroupDragObject = class(TACLTreeListCustomDragSortingObject)
  strict private
    FGroup: TACLTreeListGroup;
  protected
    procedure CheckSelection; virtual;
    function GetDropTargetClass: TACLTreeListDropTargetClass; override;
    procedure StartDropSource(AActions: TACLDropSourceActions;
      ASource: IACLDropSourceOperation; ASourceObject: TObject); override;
  public
    constructor Create(AGroup: TACLTreeListGroup); virtual;
    //# Properties
    property Group: TACLTreeListGroup read FGroup;
  end;

  { TACLTreeListSelectionRectDragObject }

  TACLTreeListSelectionRectDragObject = class(TACLTreeListCustomDragSortingObject)
  strict private
    FCapturePoint: TPoint;
    FRange1: TObject;
    FRange2: TObject;
    FSelectionMode: Boolean;

    procedure CalculateRange(const ARect: TRect; out AStart, AFinish: TObject);
    function GetContent: TACLTreeListContentViewInfo; inline;
  protected
    function CanStartSelectionMode: Boolean; virtual;
  public
    constructor Create(ANode: TACLTreeListNode);
    procedure DragFinished(ACanceled: Boolean); override;
    procedure DragMove(const P: TPoint; var ADeltaX, ADeltaY: Integer); override;
    function DragStart: Boolean; override;
    //# Properties
    property Content: TACLTreeListContentViewInfo read GetContent;
  end;

  { TACLTreeListNodeDragObject }

  TACLTreeListNodeDragObject = class(TACLTreeListSelectionRectDragObject)
  protected
    function CanStartSelectionMode: Boolean; override;
  end;

  { TACLTreeListSubClass }

  TACLTreeListDragSortingNodeDrop = procedure (Sender: TObject;
    ANode: TACLTreeListNode; AMode: TACLTreeListDropTargetInsertMode; var AHandled: Boolean) of object;
  TACLTreeListDragSortingNodeOver = procedure (Sender: TObject;
    ANode: TACLTreeListNode; AMode: TACLTreeListDropTargetInsertMode; var AAllowed: Boolean) of object;

  TACLTreeListDropEvent = procedure (Sender: TObject; Data: TACLDropTarget;
    Action: TACLDropAction; Target: TACLTreeListNode; Mode: TACLTreeListDropTargetInsertMode) of object;
  TACLTreeListDropOverEvent = procedure (Sender: TObject; Data: TACLDropTarget; var Action: TACLDropAction;
    var Target: TObject; var Mode: TACLTreeListDropTargetInsertMode; var Allow: Boolean) of object;

  TACLTreeListColumnClickEvent = procedure (Sender: TObject;
    AIndex: Integer; var AHandled: Boolean) of object;
  TACLTreeListCustomDrawNodeEvent = procedure (Sender: TObject;
    ACanvas: TCanvas; const R: TRect; ANode: TACLTreeListNode; var AHandled: Boolean) of object;
  TACLTreeListCustomDrawNodeCellEvent = procedure (Sender: TObject;
    ACanvas: TCanvas; var AData: TACLTreeListNodeCustomDrawData; var AHandled: Boolean) of object;

  TACLTreeListEditCreateEvent = function (Sender: TObject;
    const AParams: TACLInplaceInfo; var AHandled: Boolean): TComponent of object;
  TACLTreeListEditedEvent = procedure (Sender: TObject;
    AColumnIndex, ARowIndex: Integer) of object;
  TACLTreeListEditingEvent = procedure (Sender: TObject;
    AColumnIndex, ARowIndex: Integer; var AValue: string) of object;
  TACLTreeListEditInitializeEvent = procedure (Sender: TObject;
    const AParams: TACLInplaceInfo; AEdit: TComponent) of object;

  TACLTreeListConfirmationEvent = procedure (Sender: TObject; var AAllow: Boolean) of object;
  TACLTreeListGetNodeBackgroundEvent = procedure (Sender: TObject;
    ANode: TACLTreeListNode; var AColor: TAlphaColor) of object;
  TACLTreeListGetNodeCellDisplayTextEvent = procedure (Sender: TObject;
    ANode: TACLTreeListNode; AValueIndex: Integer; var AText: string) of object;
  TACLTreeListGetNodeCellStyleEvent = procedure (Sender: TObject;
    ANode: TACLTreeListNode; AColumn: TACLTreeListColumn;
    var AFontStyles: TFontStyles; var ATextAlignment: TAlignment) of object;
  TACLTreeListGetNodeClassEvent = procedure (Sender: TObject;
    var AClass: TACLTreeListNodeClass) of object;
  TACLTreeListGetNodeGroupEvent = procedure (Sender: TObject;
    ANode: TACLTreeListNode; var AGroupName: string) of object;
  TACLTreeListGetNodeHeightEvent = procedure (Sender: TObject;
    ANode: TACLTreeListNode; var AHeight: Integer) of object;
  TACLTreeListNodeCompareEvent = procedure (Sender: TObject;
    ALeft, ARight: TACLTreeListNode; var AResult: Integer) of object;
  TACLTreeListNodeFilterEvent = procedure (Sender: TObject;
    ANode: TACLTreeListNode; var AShow: Boolean) of object;
  TACLTreeListNodeEvent = procedure (Sender: TObject; ANode: TACLTreeListNode) of object;

  TACLTreeListSubClass = class(TACLCompoundControlSubClass,
    IACLTreeList,
    IACLTreeListOptionsListener)
  strict private
    FColumns: TACLTreeListColumns;
    FColumnsCustomizationMenu: TACLPopupMenu;
    FEditingController: TACLTreeListEditingController;
    FFocusedColumn: TACLTreeListColumn;
    FFocusedObject: TObject;
    FFocusing: Boolean;
    FGroups: TACLTreeListGroups;
    FIncSearch: TACLIncrementalSearch;
    FIncSearchColumnIndex: Integer;
    FOptionsBehavior: TACLTreeListOptionsBehavior;
    FOptionsCustomizing: TACLTreeListOptionsCustomizing;
    FOptionsSelection: TACLTreeListOptionsSelection;
    FOptionsView: TACLTreeListOptionsView;
    FRootNode: TACLTreeListNode;
    FSelection: TACLTreeListNodeList;
    FSorter: TACLTreeListSorter;
    FStyleInplaceEdit: TACLStyleEdit;
    FStyleInplaceEditButton: TACLStyleEditButton;
    FStyleMenu: TACLStylePopupMenu;
    FStyleTreeList: TACLStyleTreeList;

    FOnCanDeleteSelected: TACLTreeListConfirmationEvent;
    FOnColumnClick: TACLTreeListColumnClickEvent;
    FOnCompare: TACLTreeListNodeCompareEvent;
    FOnCustomDrawColumnBar: TACLCustomDrawEvent;
    FOnCustomDrawNode: TACLTreeListCustomDrawNodeEvent;
    FOnCustomDrawNodeCell: TACLTreeListCustomDrawNodeCellEvent;
    FOnCustomDrawNodeCellValue: TACLTreeListCustomDrawNodeCellEvent;
    FOnDragSorting: TNotifyEvent;
    FOnDragSortingNodeDrop: TACLTreeListDragSortingNodeDrop;
    FOnDragSortingNodeOver: TACLTreeListDragSortingNodeOver;
    FOnDrop: TACLTreeListDropEvent;
    FOnDropOver: TACLTreeListDropOverEvent;
    FOnEditCreate: TACLTreeListEditCreateEvent;
    FOnEdited: TACLTreeListEditedEvent;
    FOnEditing: TACLTreeListEditingEvent;
    FOnEditInitialize: TACLTreeListEditInitializeEvent;
    FOnEditKeyDown: TKeyEvent;
    FOnFilter: TACLTreeListNodeFilterEvent;
    FOnFocusedColumnChanged: TNotifyEvent;
    FOnFocusedNodeChanged: TNotifyEvent;
    FOnGetNodeBackground: TACLTreeListGetNodeBackgroundEvent;
    FOnGetNodeCellDisplayText: TACLTreeListGetNodeCellDisplayTextEvent;
    FOnGetNodeCellStyle: TACLTreeListGetNodeCellStyleEvent;
    FOnGetNodeChildren: TACLTreeListNodeEvent;
    FOnGetNodeClass: TACLTreeListGetNodeClassEvent;
    FOnGetNodeGroup: TACLTreeListGetNodeGroupEvent;
    FOnGetNodeHeight: TACLTreeListGetNodeHeightEvent;
    FOnIncSearch: TNotifyEvent;
    FOnNodeChecked: TACLTreeListNodeEvent;
    FOnNodeDblClicked: TACLTreeListNodeEvent;
    FOnNodeDeleted: TACLTreeListNodeEvent;
    FOnSelectionChanged: TNotifyEvent;
    FOnSorted: TNotifyEvent;
    FOnSorting: TNotifyEvent;
    FOnSortReset: TNotifyEvent;

    function GetContentViewInfo: TACLTreeListContentViewInfo; inline;
    function GetDragAndDropController: TACLTreeListDragAndDropController;
    function GetFocusedGroup: TACLTreeListGroup;
    function GetFocusedNode: TACLTreeListNode;
    function GetFocusedNodeData: Pointer;
    function GetGroup(Index: Integer): TACLTreeListGroup;
    function GetGroupCount: Integer;
    function GetHasSelection: Boolean;
    function GetHitTest: TACLTreeListHitTest;
    function GetSelected(Index: Integer): TACLTreeListNode;
    function GetSelectedCheckState: TCheckBoxState;
    function GetSelectedCount: Integer;
    function GetSorter: TACLTreeListSorter;
    function GetViewInfo: TACLTreeListViewInfo;
    function GetViewport: TPoint;
    function GetVisibleScrolls: TACLVisibleScrollBars;
    procedure SetColumns(AValue: TACLTreeListColumns);
    procedure SetFocusedColumn(AValue: TACLTreeListColumn);
    procedure SetFocusedGroup(AValue: TACLTreeListGroup);
    procedure SetFocusedNode(AValue: TACLTreeListNode);
    procedure SetFocusedNodeData(const Value: Pointer);
    procedure SetFocusedObject(AValue: TObject); overload;
    procedure SetOnGetNodeClass(const Value: TACLTreeListGetNodeClassEvent);
    procedure SetOptionsBehavior(AValue: TACLTreeListOptionsBehavior);
    procedure SetOptionsCustomizing(AValue: TACLTreeListOptionsCustomizing);
    procedure SetOptionsSelection(AValue: TACLTreeListOptionsSelection);
    procedure SetOptionsView(AValue: TACLTreeListOptionsView);
    procedure SetStyleInplaceEdit(AValue: TACLStyleEdit);
    procedure SetStyleInplaceEditButton(AValue: TACLStyleEditButton);
    procedure SetStyleMenu(AValue: TACLStylePopupMenu);
    procedure SetStyle(AValue: TACLStyleTreeList);
    procedure SetViewport(const AValue: TPoint);
  protected
    FNodeClass: TACLTreeListNodeClass;
    FStartObject: TObject;
    FTapLocation: TPoint;
    FWasSelected: Boolean;

    function CreateDragAndDropController: TACLCompoundControlDragAndDropController; override;
    function CreateHitTest: TACLHitTestInfo; override;
    function CreateColumns: TACLTreeListColumns; virtual;
    function CreateEditingController: TACLTreeListEditingController; virtual;
    function CreateGroups: TACLTreeListGroups; virtual;
    function CreateInplaceEdit(const AParams: TACLInplaceInfo; out AEdit: TComponent): Boolean; virtual;
    function CreateNode: TACLTreeListNode; virtual;
    function CreateOptionsBehavior: TACLTreeListOptionsBehavior; virtual;
    function CreateOptionsCustomizing: TACLTreeListOptionsCustomizing; virtual;
    function CreateOptionsSelection: TACLTreeListOptionsSelection; virtual;
    function CreateOptionsView: TACLTreeListOptionsView; virtual;
    function CreateSorter: TACLTreeListSorter; virtual;
    function CreateStyle: TACLStyleTreeList; virtual;
    function CreateViewInfo: TACLCompoundControlCustomViewInfo; override;

    function GetCaptionForPath(ANode: TACLTreeListNode): string; virtual;

    // Events
    function DoCanDeleteSelected: Boolean; virtual;
    function DoColumnClick(AColumn: TACLTreeListColumn): Boolean; virtual;
    procedure DoDeleteSelected; virtual;
    procedure DoDragSorting; virtual;
    function DoDragSortingDrop(ANode: TACLTreeListNode;
      AMode: TACLTreeListDropTargetInsertMode): Boolean; virtual;
    function DoDragSortingOver(ANode: TACLTreeListNode;
      AMode: TACLTreeListDropTargetInsertMode): Boolean; virtual;
    procedure DoDrop(Data: TACLDropTarget; Action: TACLDropAction;
       Target: TACLTreeListNode; Mode: TACLTreeListDropTargetInsertMode); virtual;
    procedure DoDropOver(Data: TACLDropTarget; var Action: TACLDropAction;
      var Target: TObject; var Mode: TACLTreeListDropTargetInsertMode; var Allow: Boolean); virtual;
    procedure DoFocusedColumnChanged; virtual;
    procedure DoFocusedNodeChanged; virtual;
    procedure DoGetNodeCellDisplayText(ANode: TACLTreeListNode;
      AValueIndex: Integer; var AText: string); virtual;
    procedure DoGetNodeCellStyle(AFont: TFont; ANode: TACLTreeListNode;
      AColumn: TACLTreeListColumn; out ATextAlignment: TAlignment); virtual;
    procedure DoGetNodeChildren(ANode: TACLTreeListNode); virtual;
    procedure DoGetNodeClass(var ANodeClass: TACLTreeListNodeClass); virtual;
    procedure DoGetNodeHeight(ANode: TACLTreeListNode; var AHeight: Integer); virtual;
    procedure DoNodeChecked(ANode: TACLTreeListNode); virtual;
    function DoNodeDblClicked(ANode: TACLTreeListNode): Boolean; virtual;
    procedure DoSelectionChanged; virtual;
    procedure DoSorting; virtual;
    procedure DoSorted; virtual;
    procedure DoSortReset; virtual;

    // CustomDraw Events
    function DoCustomDrawColumnBar(ACanvas: TCanvas; const R: TRect): Boolean; virtual;
    function DoCustomDrawNode(ACanvas: TCanvas; const R: TRect; ANode: TACLTreeListNode): Boolean; virtual;
    function DoCustomDrawNodeCell(ACanvas: TCanvas;
      var AData: TACLTreeListNodeCustomDrawData): Boolean; virtual;
    function DoCustomDrawNodeCellValue(ACanvas: TCanvas;
      var AData: TACLTreeListNodeCustomDrawData): Boolean; virtual;

    // InplaceEdit Events
    function DoEditCreate(const AParams: TACLInplaceInfo): TComponent; virtual;
    procedure DoEdited(ARow, AColumn: Integer); virtual;
    procedure DoEditing(ARow, AColumn: Integer; var AValue: string); virtual;
    procedure DoEditInitialize(const AParams: TACLInplaceInfo; AEdit: TComponent); virtual;
    procedure DoEditKeyDown(var AKey: Word; AShiftState: TShiftState); virtual;

    // ColumnCustomizationMenu
    procedure ColumnCustomizationMenuShow(const P: TPoint); virtual;
    procedure ColumnSetVisibilityHandler(Sender: TObject);
    function GetColumnCustomizationMenu: TACLPopupMenu; virtual;

    // Changes
    procedure ProcessChanges(AChanges: TIntegerSet = []); override;

    // Focus
    function CheckFocusedObject: BOolean;
    procedure FocusChanged; override;
    procedure SetFocusedObject(AObject: TObject; ADropSelection: Boolean; AMakeVisible: Boolean = True); overload;
    procedure ValidateFocusedObject;

    // Incremental Search
    function CheckIncSearchColumn: Boolean;
    function GetHighlightBounds(const AText: string;
      AAbsoluteColumnIndex: Integer; out AHighlightStart, AHighlightFinish: Integer): Boolean;
    procedure IncSearchChanged(Sender: TObject);
    function IncSearchContains(ANode: TACLTreeListNode): Boolean;
    procedure IncSearchFindCore(Sender: TObject; var AFound: Boolean);

    // Gestures
    procedure ProcessGesture(const AEventInfo: TGestureEventInfo; var AHandled: Boolean); override;

    // Keyboard
    function GetNearestVisible(AObject: TObject): TObject;
    function GetNextColumn(out AColumn: TACLTreeListColumn): Boolean;
    function GetNextObject(AObject: TObject; AKey: Word): TObject; virtual;
    function GetPrevColumn(out AColumn: TACLTreeListColumn): Boolean;
    function IsMultiSelectOperation(AShift: TShiftState): Boolean;
    procedure NavigateTo(AObject: TObject; AShift: TShiftState);
    procedure ProcessKeyDown(var AKey: Word; AShift: TShiftState); override;
    procedure ProcessKeyPress(var AKey: WideChar); override;
    procedure ProcessKeyUp(var AKey: Word; AShift: TShiftState); override;

    // Mouse
    procedure ProcessContextPopup(var AHandled: Boolean); override;
    procedure ProcessMouseClick(AShift: TShiftState); override;
    procedure ProcessMouseClickAtColumn(AShift: TShiftState; AColumn: TACLTreeListColumn); virtual;
    procedure ProcessMouseClickAtGroup(AShift: TShiftState; AGroup: TACLTreeListGroup); virtual;
    procedure ProcessMouseClickAtNode(AShift: TShiftState; ANode: TACLTreeListNode); virtual;
    procedure ProcessMouseDown(AButton: TMouseButton; AShift: TShiftState); override;
    procedure ProcessMouseUp(AButton: TMouseButton; AShift: TShiftState); override;
    procedure ProcessMouseWheel(ADirection: TACLMouseWheelDirection; AShift: TShiftState); override;

    // General
    function GetObjectChild(AObject: TObject): TObject;
    function GetObjectParent(AObject: TObject): TObject;
    function IsSelected(AObject: TObject): Boolean;
    procedure ToggleCheckboxes;
    procedure ToggleGroupExpanded(AGroup: TACLTreeListGroup; AShift: TShiftState);

    // IACLTreeList
    procedure IACLTreeList.NodeChecked = DoNodeChecked;
    procedure IACLTreeList.NodePopulateChildren = DoGetNodeChildren;
    function CalculateBestFit(AColumn: TACLTreeListColumn): Integer;
    function ColumnsCanCustomizeOrder: Boolean;
    function ColumnsCanCustomizeVisibility: Boolean;
    function GetAbsoluteVisibleNodes: TACLTreeListNodeList;
    function GetAutoCheckChildren: Boolean;
    function GetAutoCheckParents: Boolean;
    function GetGroupByList: TACLTreeListColumnList;
    function GetObject: TPersistent;
    function GetRootNode: TACLTreeListNode;
    function GetSortByList: TACLTreeListColumnList;
    function IsMultiSelectMode: Boolean;
    procedure GroupRemoving(AGroup: TACLTreeListGroup); virtual;
    procedure NodeRemoving(ANode: TACLTreeListNode); virtual;
    procedure NodeSetSelected(ANode: TACLTreeListNode; var AValue: Boolean);
    procedure NodeValuesChanged(AColumnIndex: Integer = -1);
    function QueryChildInterface(AChild: TObject; const IID: TGUID; var Obj): HRESULT;

    property Groups: TACLTreeListGroups read FGroups;
    property Selection: TACLTreeListNodeList read FSelection;
  public
    constructor Create(AOwner: IACLCompoundControlSubClassContainer);
    destructor Destroy; override;
    procedure BeforeDestruction; override;
    procedure Clear; virtual;
    procedure DeleteSelected; virtual;
    procedure ReloadData; virtual;
    procedure SetTargetDPI(AValue: Integer); override;
    function WantSpecialKey(Key: Word; Shift: TShiftState): Boolean; override;

    // MUI
    procedure Localize(const ASection: string); override;

    // Customized Settings
    procedure ConfigLoad(AConfig: TACLIniFile; const ASection, AItem: string); virtual;
    procedure ConfigSave(AConfig: TACLIniFile; const ASection, AItem: string); virtual;

    // Editing
    procedure StartEditing(ANode: TACLTreeListNode; AColumn: TACLTreeListColumn = nil);
    procedure StopEditing;

    // Scrolling
    procedure ExpandTo(AObject: TObject);
    procedure MakeTop(AObject: TObject);
    procedure MakeVisible(AObject: TObject);
    procedure ScrollBy(ADeltaX, ADeltaY: Integer);
    procedure ScrollByLines(ALines: Integer; ADirection: TACLMouseWheelDirection);
    procedure ScrollTo(AObject: TObject; AMode: TACLScrollToMode; AColumn: TACLTreeListColumn = nil);
    procedure ScrollHorizontally(const AScrollCode: TScrollCode); override;
    procedure ScrollVertically(const AScrollCode: TScrollCode); override;

    // Groupping
    procedure GroupBy(AColumn: TACLTreeListColumn; AResetPrevSortingParams: Boolean = False);
    procedure Regroup;
    procedure ResetGrouppingParams;

    // Sorting
    function CanMoveSelected: TACLRange;
    procedure MoveSelected(ADelta: Integer);
    procedure ResetSortingParams;
    procedure Resort;
    procedure Sort(ACustomSortProc: TACLTreeListNodeCompareEvent);
    procedure SortBy(AColumn: TACLTreeListColumn; ADirection: TACLSortDirection;
      AResetPrevSortingParams: Boolean = False); overload;
    procedure SortBy(AColumn: TACLTreeListColumn;
      AResetPrevSortingParams: Boolean = False); overload;

    // Paths
    function FindByPath(APath: string; AIgnoreCase: Boolean = True;
      AExactMatch: Boolean = False): TACLTreeListNode;
    function GetPath(ANode: TACLTreeListNode): string;
    procedure SetPath(const APath: string); virtual;

    // Selection
    procedure SelectAll; virtual;
    procedure SelectInvert;
    procedure SelectNone;
    procedure SelectObject(AObject: TObject; AMode: TACLSelectionMode; AIsMedium: Boolean); virtual;
    procedure SelectOnMouseDown(AButton: TMouseButton; AShift: TShiftState); virtual;
    procedure SelectRange(AFirstObject, ALastObject, AObjectToFocus: TObject;
      AMakeVisible, ADropSelection: Boolean; AMode: TACLSelectionMode); overload;
    procedure SelectRange(AFirstObject, ALastObject: TObject;
      AMakeVisible, ADropSelection: Boolean; AMode: TACLSelectionMode); overload;
    procedure SelectRange(AFirstObject, ALastObject: TObject;
      AShift: TShiftState); overload;

    // Styles
    procedure StyleGetColors(AEven: Boolean;
      out ABackgroundColor: TAlphaColor;
      out AForegroundColor: TColor; ANode: TACLTreeListNode = nil); virtual;
    procedure StylePrepareFont(ACanvas: TCanvas;
      AFontIndex: Integer = -1; ASuperscript: Boolean = False); virtual;

    // Data Properties
    property AbsoluteVisibleNodes: TACLTreeListNodeList read GetAbsoluteVisibleNodes;
    property Columns: TACLTreeListColumns read FColumns write SetColumns;
    property DragAndDropController: TACLTreeListDragAndDropController read GetDragAndDropController;
    property EditingController: TACLTreeListEditingController read FEditingController;
    property FocusedColumn: TACLTreeListColumn read FFocusedColumn write SetFocusedColumn;
    property FocusedGroup: TACLTreeListGroup read GetFocusedGroup write SetFocusedGroup;
    property FocusedNode: TACLTreeListNode read GetFocusedNode write SetFocusedNode;
    property FocusedNodeData: Pointer read GetFocusedNodeData write SetFocusedNodeData;
    property FocusedObject: TObject read FFocusedObject write SetFocusedObject;
    property Group[Index: Integer]: TACLTreeListGroup read GetGroup;
    property GroupCount: Integer read GetGroupCount;

    property HasSelection: Boolean read GetHasSelection;
    property IncSearch: TACLIncrementalSearch read FIncSearch;
    property IncSearchColumnIndex: Integer read FIncSearchColumnIndex;

    property ContentViewInfo: TACLTreeListContentViewInfo read GetContentViewInfo;
    property HitTest: TACLTreeListHitTest read GetHitTest;
    property RootNode: TACLTreeListNode read GetRootNode;
    property Selected[Index: Integer]: TACLTreeListNode read GetSelected;
    property SelectedCheckState: TCheckBoxState read GetSelectedCheckState;
    property SelectedCount: Integer read GetSelectedCount;
    property Sorter: TACLTreeListSorter read GetSorter;
    property ViewInfo: TACLTreeListViewInfo read GetViewInfo;
    property Viewport: TPoint read GetViewport write SetViewport;
    property VisibleScrolls: TACLVisibleScrollBars read GetVisibleScrolls;

    // Options Properties
    property OptionsBehavior: TACLTreeListOptionsBehavior read FOptionsBehavior write SetOptionsBehavior;
    property OptionsCustomizing: TACLTreeListOptionsCustomizing read FOptionsCustomizing write SetOptionsCustomizing;
    property OptionsSelection: TACLTreeListOptionsSelection read FOptionsSelection write SetOptionsSelection;
    property OptionsView: TACLTreeListOptionsView read FOptionsView write SetOptionsView;
    property StyleInplaceEdit: TACLStyleEdit read FStyleInplaceEdit write SetStyleInplaceEdit;
    property StyleInplaceEditButton: TACLStyleEditButton read FStyleInplaceEditButton write SetStyleInplaceEditButton;
    property StyleMenu: TACLStylePopupMenu read FStyleMenu write SetStyleMenu;
    property Style: TACLStyleTreeList read FStyleTreeList write SetStyle;

    // Events
    property OnCanDeleteSelected: TACLTreeListConfirmationEvent read FOnCanDeleteSelected write FOnCanDeleteSelected;
    property OnColumnClick: TACLTreeListColumnClickEvent read FOnColumnClick write FOnColumnClick;
    property OnCompare: TACLTreeListNodeCompareEvent read FOnCompare write FOnCompare;
    property OnCustomDrawColumnBar: TACLCustomDrawEvent read FOnCustomDrawColumnBar write FOnCustomDrawColumnBar;
    property OnCustomDrawNode: TACLTreeListCustomDrawNodeEvent read FOnCustomDrawNode write FOnCustomDrawNode;
    property OnCustomDrawNodeCell: TACLTreeListCustomDrawNodeCellEvent read FOnCustomDrawNodeCell write FOnCustomDrawNodeCell;
    property OnCustomDrawNodeCellValue: TACLTreeListCustomDrawNodeCellEvent read FOnCustomDrawNodeCellValue write FOnCustomDrawNodeCellValue;
    property OnDragSorting: TNotifyEvent read FOnDragSorting write FOnDragSorting;
    property OnDragSortingNodeDrop: TACLTreeListDragSortingNodeDrop read FOnDragSortingNodeDrop write FOnDragSortingNodeDrop;
    property OnDragSortingNodeOver: TACLTreeListDragSortingNodeOver read FOnDragSortingNodeOver write FOnDragSortingNodeOver;
    property OnDrop: TACLTreeListDropEvent read FOnDrop write FOnDrop;
    property OnDropOver: TACLTreeListDropOverEvent read FOnDropOver write FOnDropOver;
    property OnEditCreate: TACLTreeListEditCreateEvent read FOnEditCreate write FOnEditCreate;
    property OnEdited: TACLTreeListEditedEvent read FOnEdited write FOnEdited;
    property OnEditing: TACLTreeListEditingEvent read FOnEditing write FOnEditing;
    property OnEditInitialize: TACLTreeListEditInitializeEvent read FOnEditInitialize write FOnEditInitialize;
    property OnEditKeyDown: TKeyEvent read FOnEditKeyDown write FOnEditKeyDown;
    property OnFilter: TACLTreeListNodeFilterEvent read FOnFilter write FOnFilter;
    property OnFocusedColumnChanged: TNotifyEvent read FOnFocusedColumnChanged write FOnFocusedColumnChanged;
    property OnFocusedNodeChanged: TNotifyEvent read FOnFocusedNodeChanged write FOnFocusedNodeChanged;
    property OnGetNodeBackground: TACLTreeListGetNodeBackgroundEvent read FOnGetNodeBackground write FOnGetNodeBackground;
    property OnGetNodeCellDisplayText: TACLTreeListGetNodeCellDisplayTextEvent read FOnGetNodeCellDisplayText write FOnGetNodeCellDisplayText;
    property OnGetNodeCellStyle: TACLTreeListGetNodeCellStyleEvent read FOnGetNodeCellStyle write FOnGetNodeCellStyle;
    property OnGetNodeChildren: TACLTreeListNodeEvent read FOnGetNodeChildren write FOnGetNodeChildren;
    property OnGetNodeClass: TACLTreeListGetNodeClassEvent read FOnGetNodeClass write SetOnGetNodeClass;
    property OnGetNodeGroup: TACLTreeListGetNodeGroupEvent read FOnGetNodeGroup write FOnGetNodeGroup;
    property OnGetNodeHeight: TACLTreeListGetNodeHeightEvent read FOnGetNodeHeight write FOnGetNodeHeight;
    property OnIncSearch: TNotifyEvent read FOnIncSearch write FOnIncSearch;
    property OnNodeChecked: TACLTreeListNodeEvent read FOnNodeChecked write FOnNodeChecked;
    property OnNodeDblClicked: TACLTreeListNodeEvent read FOnNodeDblClicked write FOnNodeDblClicked;
    property OnNodeDeleted: TACLTreeListNodeEvent read FOnNodeDeleted write FOnNodeDeleted;
    property OnSelectionChanged: TNotifyEvent read FOnSelectionChanged write FOnSelectionChanged;
    property OnSorted: TNotifyEvent read FOnSorted write FOnSorted;
    property OnSorting: TNotifyEvent read FOnSorting write FOnSorting;
    property OnSortReset: TNotifyEvent read FOnSortReset write FOnSortReset;
  end;

implementation

uses
{$IFNDEF FPC}
  ACL.Graphics.SkinImageSet,
{$ENDIF}
  ACL.Utils.FileSystem,
  ACL.Utils.Messaging,
  ACL.Utils.Strings;

const
  sErrorCannotChangeNodeClass = 'Cannot change class of nodes if nodes are already created';
  sErrorCannotEditHiddenCell = 'Cannot edit a hidden cell';

type
  TACLTreeListColumnAccess = class(TACLTreeListColumn);
  TACLTreeListNodeAccess = class(TACLTreeListNode);

{ TACLStyleTreeList }

procedure TACLStyleTreeList.DrawBackground(
  ACanvas: TCanvas; const R: TRect; ABorders: TACLBorders);
begin
  acFillRect(ACanvas, R, BackgroundColor.Value);
  acDrawFrameEx(ACanvas, R, BorderColor.Value, ABorders);
end;

procedure TACLStyleTreeList.DrawCheckMark(ACanvas: TCanvas;
  const R: TRect; AState: TACLButtonState; ACheckBoxState: TCheckBoxState);
begin
  if not R.IsEmpty then
    CheckMark.Draw(ACanvas, R, Ord(ACheckBoxState) * 5 + Ord(AState));
end;

procedure TACLStyleTreeList.DrawGridline(
  ACanvas: TCanvas; ARect: TRect; ASide: TACLBorder);
var
  LColor: TColor;
begin
  LColor := GridColor.AsColor;
  if LColor = clNone then Exit;
  case ASide of
    TACLBorder.mLeft:
      ARect.Right := ARect.Left + 1;
    TACLBorder.mTop:
      ARect.Bottom := ARect.Top + 1;
    TACLBorder.mRight:
      ARect.Left := ARect.Right - 1;
    TACLBorder.mBottom:
      ARect.Top := ARect.Bottom - 1;
  end;
  ACanvas.Brush.Color := LColor;
  ACanvas.FillRect(ARect);
end;

procedure TACLStyleTreeList.DrawGroupExpandButton(
  ACanvas: TCanvas; const R: TRect; AExpanded: Boolean);
begin
  GroupHeaderExpandButton.Draw(ACanvas, R, Ord(AExpanded));
end;

procedure TACLStyleTreeList.DrawGroupHeader(ACanvas: TCanvas; const R: TRect; ABorders: TACLBorders);
begin
  acFillRect(ACanvas, R, GroupHeaderColor.Value);
  acDrawFrameEx(ACanvas, R, GroupHeaderColorBorder.Value, ABorders);
end;

procedure TACLStyleTreeList.DrawHeader(ACanvas: TCanvas; const R: TRect; ABorders: TACLBorders);
begin
  ColumnHeader.Draw(ACanvas, R, 0, ABorders);
end;

procedure TACLStyleTreeList.DrawHeaderSortingArrow(
  ACanvas: TCanvas; const R: TRect; ADirection, AEnabled: Boolean);
begin
  ColumnHeaderSortingArrow.Draw(ACanvas, R, Ord(ADirection) * 2 + Ord(AEnabled));
end;

procedure TACLStyleTreeList.DrawRowExpandButton(
  ACanvas: TCanvas; const R: TRect; AExpanded, ASelected: Boolean);
var
  AIndex: Integer;
begin
  AIndex := Ord(AExpanded);
  if RowExpandButton.FrameCount >= 4 then
    Inc(AIndex, 2 * Ord(ASelected));
  RowExpandButton.Draw(ACanvas, R, AIndex);
end;

procedure TACLStyleTreeList.InitializeResources;
begin
  BorderColor.InitailizeDefaults('EditBox.Colors.Border', True);
  BackgroundColor.InitailizeDefaults('EditBox.Colors.Content', True);
//  BackgroundColorDisabled.InitailizeDefaults('EditBox.Colors.ContentDisabled', True);

  GridColor.InitailizeDefaults('TreeList.Colors.Grid', True);
  IncSearchColor.InitailizeDefaults('TreeList.Colors.IncSearch');
  IncSearchColorText.InitailizeDefaults('TreeList.Colors.IncSearchText');
  SelectionRectColor.InitailizeDefaults('TreeList.Colors.SelectionRect', True);

  ColumnHeader.InitailizeDefaults('TreeList.Textures.ColumnHeader');
  ColumnHeaderFont.InitailizeDefaults('TreeList.Fonts.ColumnHeader');
  ColumnHeaderSortingArrow.InitailizeDefaults('TreeList.Textures.ColumnHeaderSortingArrow');

  GroupHeaderColor.InitailizeDefaults('TreeList.Colors.GroupHeader', True);
  GroupHeaderColorBorder.InitailizeDefaults('TreeList.Colors.GroupHeaderBorder', True);

  GroupHeaderContentOffsets.InitailizeDefaults('TreeList.Margins.GroupHeaderContentOffsets', Rect(4, 4, 4, 4));
  GroupHeaderExpandButton.InitailizeDefaults('TreeList.Textures.GroupHeaderExpandButton');
  GroupHeaderFont.InitailizeDefaults('TreeList.Fonts.GroupHeader');

  RowColor1.InitailizeDefaults('TreeList.Colors.Row1', True);
  RowColor2.InitailizeDefaults('TreeList.Colors.Row2', True);
  RowColorText.InitailizeDefaults('EditBox.Colors.Text');
  RowColorDisabledText.InitailizeDefaults('EditBox.Colors.TextDisabled');
  RowColorFocused.InitailizeDefaults('TreeList.Colors.RowFocused', True);
  RowColorFocusedText.InitailizeDefaults('TreeList.Colors.RowFocusedText');
  RowColorHovered.InitailizeDefaults('TreeList.Colors.RowHovered', True);
  RowColorHoveredText.InitailizeDefaults('TreeList.Colors.RowHoveredText');
  RowColorSelected.InitailizeDefaults('TreeList.Colors.RowSelected', True);
  RowColorSelectedInactive.InitailizeDefaults('TreeList.Colors.RowSelectedInactive', True);
  RowColorSelectedText.InitailizeDefaults('TreeList.Colors.RowSelectedText');
  RowColorSelectedTextInactive.InitailizeDefaults('TreeList.Colors.RowSelectedTextInactive');
  RowContentOffsets.InitailizeDefaults('TreeList.Margins.RowContentOffsets', Rect(4, 4, 4, 4));
  RowCornerRadius.InitailizeDefaults('TreeList.Margins.RowCornerRadius', 0);
  RowExpandButton.InitailizeDefaults('TreeList.Textures.RowExpandButton');

  FocusRectColor.InitailizeDefaults('', clDefault);
  CheckMark.InitailizeDefaults('Buttons.Textures.CheckBox');
end;

function TACLStyleTreeList.GetRowColorText(Enabled: Boolean): TColor;
begin
  if Enabled then
    Result := RowColorText.AsColor
  else
    Result := RowColorDisabledText.AsColor;
end;

{ TACLTreeListCustomViewInfo }

function TACLTreeListCustomViewInfo.GetSubClass: TACLTreeListSubClass;
begin
  Result := inherited SubClass as TACLTreeListSubClass;
end;

{ TACLTreeListColumnViewInfo }

constructor TACLTreeListColumnViewInfo.Create(ASubClass: TACLCompoundControlSubClass; AColumn: TACLTreeListColumn);
begin
  inherited Create(ASubClass);
  FColumn := AColumn;
end;

function TACLTreeListColumnViewInfo.CalculateAutoWidth: Integer;
begin
  Result := Bounds.Width - TextRect.Width;
  if Column.TextVisible then
  begin
    SubClass.StylePrepareFont(MeasureCanvas, TACLStyleTreeList.IndexColumnHeaderFont);
    Inc(Result, acTextSize(MeasureCanvas, Column.Caption).cx);
  end
end;

function TACLTreeListColumnViewInfo.CalculateBestFit: Integer;
begin
  Result := Max(CalculateAutoWidth, NodeViewInfo.CalculateCellAutoWidth(SubClass.AbsoluteVisibleNodes, Column));
end;

function TACLTreeListColumnViewInfo.CalculateHitTest(const AInfo: TACLHitTestInfo): Boolean;
begin
  Result := inherited CalculateHitTest(AInfo);
  if Result then
  begin
    if (Column <> nil) and not Column.TextVisible then
    begin
      AInfo.HintData.Area := Bounds;
      AInfo.HintData.Text := Column.Caption;
      AInfo.HintData.TextRect := Bounds;
    end
    else
      if AInfo.CalcHintData and (CalculateAutoWidth > Bounds.Width) then
      begin
        SubClass.StylePrepareFont(MeasureCanvas, TACLStyleTreeList.IndexColumnHeaderFont);
        AInfo.HintData.Font := acFontToString(MeasureCanvas.Font);
        AInfo.HintData.Text := Column.Caption;
        AInfo.HintData.TextRect := TextRect;
        AInfo.HintData.TextRect.CenterVert(acFontHeight(MeasureCanvas));
        AInfo.HintData.Area := Bounds;
      end;

    if PtInRect(CheckBoxRect, AInfo.Point) then
    begin
      AInfo.Cursor := crHandPoint;
      AInfo.IsCheckable := True;
      AInfo.Data[cchdSubPart] := Pointer(cchtCheckable);
    end
    else

    if SubClass.OptionsCustomizing.ColumnWidth then
      if CanResize and (Bounds.Right - AInfo.Point.X <= dpiApply(acResizeHitTestAreaSize, CurrentDpi)) then
      begin
        AInfo.Cursor := crHSplit;
        AInfo.IsResizable := True;
      end;
  end;
end;

function TACLTreeListColumnViewInfo.CreateDragObject(const AHitTest: TACLHitTestInfo): TACLCompoundControlDragObject;
begin
  if AHitTest.IsResizable then
    Result := TACLTreeListColumnDragResizeObject.Create(Self)
  else
    Result := TACLTreeListColumnDragMoveObject.Create(Self);
end;

procedure TACLTreeListColumnViewInfo.CalculateSortArea(var R: TRect);
var
  ASortArrowSize: TSize;
begin
  SortByIndex := Column.SortByIndex;

  ASortArrowSize := SortArrowIndexSize;
  FSortArrowIndexRect := R.Split(srRight, ASortArrowSize.cx);
  FSortArrowIndexRect.Height := ASortArrowSize.cy;
  R.Right := SortArrowIndexRect.Left;

  if SortByIndex >= 0 then
    ASortArrowSize := SubClass.Style.ColumnHeaderSortingArrow.FrameSize
  else
    ASortArrowSize := NullSize;

  FSortArrowRect := R.Split(srRight, ASortArrowSize.cx);
  FSortArrowRect.CenterVert(ASortArrowSize.cy);
  R.Right := SortArrowRect.Left;

  FSortArrowIndexRect.SetLocation(FSortArrowIndexRect.Left, SortArrowRect.Top + 4);
end;

procedure TACLTreeListColumnViewInfo.CalculateImageRect(var R: TRect; AHasText: Boolean);
var
  LImageSize: TSize;
begin
  if Column.ImageIndex >= 0 then
    LImageSize := acGetImageListSize(OptionsColumns.Images, CurrentDpi)
  else
    LImageSize := NullSize;

  FImageRect := R;
  if AHasText then
  begin
    FImageRect.CenterVert(LImageSize.cY);
    FImageRect.Width := LImageSize.cx;
    R.Left := acElementRectIncludeOffset(ImageRect, SubClass.CurrentDpi).Right;
  end
  else
  begin
    FImageRect.Center(LImageSize);
    R.Left := R.Right;
  end;
end;

procedure TACLTreeListColumnViewInfo.CalculateCheckBox(var R: TRect);
begin
  if IsFirst and SubClass.OptionsView.CheckBoxes then
  begin
    NodeViewInfo.Initialize(nil);
    Dec(R.Left, NodeViewInfo.FTextExtends[False].Left);
    FCheckBoxRect := R;
    FCheckBoxRect.CenterVert(NodeViewInfo.CheckBoxRect.Height);
    FCheckBoxRect.Left := R.Left + NodeViewInfo.CheckBoxRect.Left;
    FCheckBoxRect.Right := R.Left + NodeViewInfo.CheckBoxRect.Right;
    R.Left := CheckBoxRect.Right + dpiApply(acIndentBetweenElements, CurrentDpi);
  end
  else
    FCheckBoxRect := NullRect;
end;

procedure TACLTreeListColumnViewInfo.CalculateContentRects(R: TRect);
begin
  R.Content(SubClass.Style.ColumnHeader.ContentOffsets);
  CalculateCheckBox(R);
  CalculateSortArea(R);
  R.Right := SortArrowRect.Left - IfThen(SortArrowRect.Width > 0, dpiApply(acIndentBetweenElements, CurrentDpi));
  CalculateImageRect(R, (Column = nil) or Column.TextVisible);
  FTextRect := R;
end;

procedure TACLTreeListColumnViewInfo.DoCalculate(AChanges: TIntegerSet);
begin
  inherited DoCalculate(AChanges);
  if [cccnStruct] * AChanges <> [] then
    FSortArrowIndexSize := InvalidSize;
  if [cccnLayout, cccnStruct] * AChanges <> [] then
  begin
    FBorders := [mRight, mBottom];
    if OptionsColumns.AutoWidth and IsLast then
      Exclude(FBorders, mRight);
    if not (mTop in SubClass.OptionsView.Borders) then
      Include(FBorders, mTop);
  end;
  if [cccnViewport, cccnLayout, cccnStruct] * AChanges <> [] then
    CalculateContentRects(Bounds);
  if ([tlcnCheckState, cccnStruct] * AChanges <> []) and IsFirst then
    FCheckState := SubClass.RootNode.ChildrenCheckState;
end;

procedure TACLTreeListColumnViewInfo.DoDraw(ACanvas: TCanvas);
var
  ASavedClipRegion: TRegionHandle;
begin
  if acStartClippedDraw(ACanvas, Bounds, ASavedClipRegion) then
  try
    SubClass.StylePrepareFont(ACanvas, TACLStyleTreeList.IndexColumnHeaderFont);
    SubClass.Style.DrawHeader(ACanvas, Bounds, Borders);
    SubClass.Style.DrawCheckMark(ACanvas, CheckBoxRect, CheckBoxState, CheckState);
    acDrawImage(ACanvas, ImageRect, OptionsColumns.Images, Column.ImageIndex);
    acTextDraw(ACanvas, Column.Caption, TextRect, Column.TextAlign, taVerticalCenter, True);
    DoDrawSortMark(ACanvas);
  finally
    acEndClippedDraw(ACanvas, ASavedClipRegion);
  end;
end;

procedure TACLTreeListColumnViewInfo.DoDrawSortMark(ACanvas: TCanvas);
begin
  if SortByIndex >= 0 then
  begin
    SubClass.StylePrepareFont(ACanvas, TACLStyleTreeList.IndexColumnHeaderFont, True);
    SubClass.Style.DrawHeaderSortingArrow(ACanvas, SortArrowRect, Column.SortDirection <> sdDescending, True);
    if not SortArrowIndexRect.IsEmpty then
      acTextOut(ACanvas, SortArrowIndexRect.Left, SortArrowIndexRect.Top, IntToStr(SortByIndex + 1));
  end;
end;

procedure TACLTreeListColumnViewInfo.InitializeActualWidth;
begin
  ActualWidth := dpiApply(Column.Width, CurrentDpi);
end;

procedure TACLTreeListColumnViewInfo.OnHotTrack(Action: TACLHotTrackAction);
begin
  Invalidate;
end;

procedure TACLTreeListColumnViewInfo.SetSortByIndex(AValue: Integer);
begin
  if FSortByIndex <> AValue then
  begin
    FSortByIndex := AValue;
    FSortArrowIndexSize := InvalidSize;
  end;
end;

function TACLTreeListColumnViewInfo.CanResize: Boolean;
begin
  Result := Column.CanResize and (not OptionsColumns.AutoWidth or (SubClass.Columns.Count > 1));
end;

function TACLTreeListColumnViewInfo.GetCheckBoxState: TACLButtonState;
begin
  Result := SubClass.CalculateState(Self, cchtCheckable)
end;

function TACLTreeListColumnViewInfo.GetColumnBarViewInfo: TACLTreeListColumnBarViewInfo;
begin
  Result := SubClass.ViewInfo.Content.ColumnBarViewInfo;
end;

function TACLTreeListColumnViewInfo.GetOptionsColumns: TACLTreeListOptionsViewColumns;
begin
  Result := SubClass.OptionsView.Columns;
end;

function TACLTreeListColumnViewInfo.GetSortArrowIndexSize: TSize;
begin
  if FSortArrowIndexSize.cx < 0 then
  begin
    if (SortByIndex >= 0) and IsMultiColumnSorting then
    begin
      SubClass.StylePrepareFont(MeasureCanvas, TACLStyleTreeList.IndexColumnHeaderFont, True);
      FSortArrowIndexSize := acTextSize(MeasureCanvas, IntToStr(SortByIndex + 1));
    end
    else
      FSortArrowIndexSize := NullSize;
  end;
  Result := FSortArrowIndexSize;
end;

function TACLTreeListColumnViewInfo.GetIsFirst: Boolean;
begin
  Result := VisibleIndex = 0;
end;

function TACLTreeListColumnViewInfo.GetIsLast: Boolean;
begin
  Result := VisibleIndex + 1 = ColumnBarViewInfo.ChildCount;
end;

function TACLTreeListColumnViewInfo.GetIsMultiColumnSorting: Boolean;
begin
  Result := SubClass.GetSortByList.Count > 1;
end;

function TACLTreeListColumnViewInfo.GetNodeViewInfo: TACLTreeListNodeViewInfo;
begin
  Result := SubClass.ViewInfo.Content.NodeViewInfo;
end;

{ TACLTreeListColumnBarViewInfo }

function TACLTreeListColumnBarViewInfo.GetColumnViewInfo(
  AColumn: TACLTreeListColumn; out AViewInfo: TACLTreeListColumnViewInfo): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to ChildCount - 1 do
    if Children[I].Column = AColumn then
    begin
      AViewInfo := Children[I];
      Exit(True);
    end;
end;

function TACLTreeListColumnBarViewInfo.MeasureHeight: Integer;
begin
  Result := SubClass.OptionsView.Columns.Height;
  if Result = tlAutoHeight then
    Result := CalculateAutoHeight
  else
    Result := dpiApply(Result, CurrentDpi);
end;

function TACLTreeListColumnBarViewInfo.MeasureWidth: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to ChildCount - 1 do
    Inc(Result, Children[I].ActualWidth);
end;

function TACLTreeListColumnBarViewInfo.AddColumnCell(AColumn: TACLTreeListColumn): TACLTreeListColumnViewInfo;
begin
  Result := CreateColumnViewInfo(AColumn);
  Result.FAbsoluteIndex := AColumn.Index;
  Result.FVisibleIndex := ChildCount;
  FChildren.Add(Result);
end;

function TACLTreeListColumnBarViewInfo.CreateColumnViewInfo(AColumn: TACLTreeListColumn): TACLTreeListColumnViewInfo;
begin
  Result := TACLTreeListColumnViewInfo.Create(SubClass, AColumn);
end;

function TACLTreeListColumnBarViewInfo.CalculateAutoHeight: Integer;
begin
  SubClass.StylePrepareFont(MeasureCanvas, TACLStyleTreeList.IndexColumnHeaderFont);
  Result := SubClass.Style.ColumnHeader.ContentOffsets.MarginsHeight +
    Max(SubClass.Style.CheckMark.FrameHeight, acFontHeight(MeasureCanvas));
end;

procedure TACLTreeListColumnBarViewInfo.CalculateAutoWidth(const R: TRect);
var
  ADelta: Integer;
  AList: TList;
  AOverlap: Integer;
  AOverlapPrev: Integer;
  APrevWidth: Integer;
  AViewInfo: TACLTreeListColumnViewInfo;
  I: Integer;
begin
  AList := GetResizableColumnsList;
  try
    if AList.Count > 0 then
    begin
      AOverlap := 0;
      repeat
        AOverlapPrev := AOverlap;
        AOverlap := R.Width - MeasureWidth;
        ADelta := AOverlap div AList.Count;
        if ADelta = 0 then
          ADelta := Sign(AOverlap);
        for I := 0 to AList.Count - 1 do
        begin
          if AOverlap = 0 then Break;
          AViewInfo := TACLTreeListColumnViewInfo(AList[I]);
          APrevWidth := AViewInfo.ActualWidth;
          AViewInfo.ActualWidth := Max(tlColumnMinWidth, AViewInfo.ActualWidth + ADelta);
          if AViewInfo.Column <> nil then
            AViewInfo.ActualWidth := Max(AViewInfo.ActualWidth, AViewInfo.Column.MinWidth);
          Dec(AOverlap, AViewInfo.ActualWidth - APrevWidth);
        end;
      until AOverlap = AOverlapPrev;
    end;
  finally
    AList.Free;
  end;
end;

procedure TACLTreeListColumnBarViewInfo.CalculateChildren(R: TRect; const AChanges: TIntegerSet);
var
  I: Integer;
  LRect: TRect;
  LViewInfo: TACLTreeListColumnViewInfo;
begin
  for I := 0 to ChildCount - 1 do
    Children[I].InitializeActualWidth;

  if SubClass.OptionsView.Columns.AutoWidth then
  begin
    if sbVertical in SubClass.ViewInfo.Content.VisibleScrollBars then
      R.Right := SubClass.ViewInfo.Content.ScrollBarVert.Bounds.Left;
    CalculateAutoWidth(R);
  end;

  for I := 0 to ChildCount - 1 do
  begin
    LRect := R;
    LViewInfo := Children[I];
    LRect.Width := LViewInfo.ActualWidth;
    LViewInfo.Calculate(LRect, AChanges);
    R.Left := LViewInfo.Bounds.Right;
  end;
end;

procedure TACLTreeListColumnBarViewInfo.DoCalculate(AChanges: TIntegerSet);
begin
  inherited DoCalculate(AChanges);
  CalculateChildren(Bounds, AChanges);
end;

procedure TACLTreeListColumnBarViewInfo.DoDraw(ACanvas: TCanvas);
const
  BordersMap: array[Boolean] of TACLBorders = ([mTop, mBottom], [mBottom]);
begin
  if not SubClass.DoCustomDrawColumnBar(ACanvas, Bounds) then
  begin
    inherited DoDraw(ACanvas);
    SubClass.Style.DrawHeader(ACanvas, GetFreeSpaceArea, BordersMap[mTop in SubClass.OptionsView.Borders]);
  end;
end;

procedure TACLTreeListColumnBarViewInfo.RecreateSubCells;
var
  AColumn: TACLTreeListColumn;
  I: Integer;
begin
  inherited;
  for I := 0 to SubClass.Columns.Count - 1 do
  begin
    AColumn := SubClass.Columns.ItemsByDrawingIndex[I];
    if AColumn.Visible then
      AddColumnCell(AColumn);
  end;
end;

function TACLTreeListColumnBarViewInfo.GetChild(Index: Integer): TACLTreeListColumnViewInfo;
begin
  Result := TACLTreeListColumnViewInfo(inherited Children[Index]);
end;

function TACLTreeListColumnBarViewInfo.GetFreeSpaceArea: TRect;
begin
  Result := Bounds;
  if ChildCount > 0 then
    Result.Left := Children[ChildCount - 1].Bounds.Right;
end;

function TACLTreeListColumnBarViewInfo.GetResizableColumnsList: TList;
var
  ACell: TACLTreeListColumnViewInfo;
  I: Integer;
begin
  Result := TList.Create;
  Result.Capacity := ChildCount;
  for I := 0 to ChildCount - 1 do
  begin
    ACell := Children[I];
    if ACell.Column.CanResize then
      Result.Add(ACell);
  end;
end;

function TACLTreeListColumnBarViewInfo.GetSubClass: TACLTreeListSubClass;
begin
  Result := inherited SubClass as TACLTreeListSubClass;
end;

{ TACLTreeListNodeCustomDrawData }

procedure TACLTreeListNodeCustomDrawData.Init;
begin
  FillChar(Self, SizeOf(Self), 0);
end;

{ TACLTreeListContentCell }

procedure TACLTreeListContentCell.OnHotTrack(Action: TACLHotTrackAction);
var
  LSubClass: TACLTreeListSubClass;
begin
  LSubClass := TACLTreeListContentCellViewInfo(ViewInfo).SubClass;
  if LSubClass.OptionsBehavior.HotTrack or (Action = htaSwitchPart) then
    LSubClass.InvalidateRect(Bounds);
end;

{ TACLTreeListContentCellViewInfo }

constructor TACLTreeListContentCellViewInfo.Create(AOwner: TACLTreeListContentViewInfo);
begin
  inherited Create(AOwner);
  FOwner := AOwner;
  FSubClass := AOwner.SubClass;
end;

function TACLTreeListContentCellViewInfo.IsFocused: Boolean;
begin
  Result := (FData <> nil) and (FData = SubClass.FocusedObject) and SubClass.Focused;
end;

function TACLTreeListContentCellViewInfo.GetFocusRectColor: TColor;
begin
  Result := SubClass.Style.FocusRectColor.AsColor;
end;

{ TACLTreeListGroupViewInfo }

procedure TACLTreeListGroupViewInfo.Calculate(AWidth, AHeight: Integer);
begin
  inherited Calculate(AWidth, AHeight);
  FModernView := SubClass.OptionsView.GroupStyle > gsClassic;
  FIndentBetweenElements := dpiApply(acIndentBetweenElements, SubClass.CurrentDpi);
  FHasHorzSeparators := FModernView and (tlglHorzontal in SubClass.OptionsView.Nodes.GridLines);
  FExpandButtonVisible := SubClass.OptionsBehavior.GroupsAllowCollapse;

  FTextRect := Bounds;
  FTextRect.Content(GetContentOffsets);
  Inc(FTextRect.Left, Owner.ViewportX);

  CalculateExpandButton(FTextRect);
  CalculateCheckBox(FTextRect);
end;

function TACLTreeListGroupViewInfo.CalculateAutoHeight: Integer;
begin
  SubClass.StylePrepareFont(MeasureCanvas, TACLStyleTreeList.IndexGroupHeaderFont);
  Result := acFontHeight(MeasureCanvas) + GetContentOffsets.MarginsHeight;
end;

procedure TACLTreeListGroupViewInfo.CalculateCheckBox(var R: TRect);
begin
  FCheckBoxRect := Owner.NodeViewInfo.CheckBoxRect;
  if not FCheckBoxRect.IsEmpty then
  begin
    FCheckBoxRect.Offset(0, acHalfCoordinate(R.Height - FCheckBoxRect.Height));
    R.Left := CheckBoxRect.Right + FIndentBetweenElements;
  end;
end;

procedure TACLTreeListGroupViewInfo.CalculateExpandButton(var R: TRect);
var
  LSize: TSize;
begin
  if ExpandButtonVisible then
  begin
    LSize := SubClass.Style.GroupHeaderExpandButton.FrameSize;
    FExpandButtonRect := R.Split(srRight, LSize.cx);
    FExpandButtonRect.CenterVert(LSize.cy);
    R.Right := ExpandButtonRect.Left - FIndentBetweenElements;
  end;
end;

function TACLTreeListGroupViewInfo.CreateDragObject(
  const AInfo: TACLHitTestInfo): TACLCompoundControlDragObject;
begin
  if acIsShiftPressed([ssShift], AInfo.Shift) then
    Result := TACLTreeListSelectionRectDragObject.Create(nil)
  else
    Result := TACLTreeListGroupDragObject.Create(TACLTreeListHitTest(AInfo).Group);
end;

procedure TACLTreeListGroupViewInfo.DoDraw(ACanvas: TCanvas);
var
  LRect: TRect;
  LSize: TSize;
  LText: string;
begin
  if not FModernView then
  begin
    LRect := Bounds;
    Dec(LRect.Top); // to merge with node gridline
    SubClass.Style.DrawGroupHeader(ACanvas, LRect);
  end;

  // Buttons
  SubClass.Style.DrawCheckMark(ACanvas, CheckBoxRect, CheckBoxState, Group.CheckBoxState);
  if ExpandButtonVisible then
    SubClass.Style.DrawGroupExpandButton(ACanvas, ExpandButtonRect, Group.Expanded);

  // Caption
  SubClass.StylePrepareFont(ACanvas, TACLStyleTreeList.IndexGroupHeaderFont);
  LRect := TextRect;
  LText := Group.Caption;
  LSize := acTextSize(ACanvas, LText);
  if LSize.Height <= LRect.Height then
  begin
    acTextEllipsize(ACanvas, LText, LSize, LRect.Width);
    LRect.CenterVert(LSize.Height);
    LRect.Width := LSize.Width;
    acTextOut(ACanvas, LRect.Left, LRect.Top, LText);
  end;
  FFocusRect := LRect.InflateTo(acTextIndent);

  if not Group.Expanded and Group.Selected then
    acDrawFrame(ACanvas, FFocusRect, GetFocusRectColor);

  // Separator
  if FModernView then
  begin
    LRect := TextRect;
    LRect.Left := FFocusRect.Right + FIndentBetweenElements;
    LRect.CenterVert(1);
    ACanvas.Brush.Color := SubClass.Style.GroupHeaderColorBorder.AsColor;
    ACanvas.FillRect(LRect);
  end;

  // Gridline
  if FHasHorzSeparators and Group.Expanded then
    SubClass.Style.DrawGridline(ACanvas, Bounds, mBottom);
end;

function TACLTreeListGroupViewInfo.GetCheckBoxState: TACLButtonState;
begin
  Result := SubClass.CalculateState(Group, cchtCheckable)
end;

function TACLTreeListGroupViewInfo.GetContentOffsets: TRect;
begin
  Result := dpiApply(SubClass.Style.GroupHeaderContentOffsets.Value, SubClass.CurrentDpi);
end;

function TACLTreeListGroupViewInfo.GetFocusRect: TRect;
begin
  Result := FFocusRect;
end;

function TACLTreeListGroupViewInfo.GetFocusRectColor: TColor;
begin
  Result := SubClass.Style.GroupHeaderFont.Color.ToColor;
end;

function TACLTreeListGroupViewInfo.GetGroup: TACLTreeListGroup;
begin
  Result := TACLTreeListGroup(FData);
end;

function TACLTreeListGroupViewInfo.HasFocusRect: Boolean;
begin
  Result := IsFocused and SubClass.Focused;
end;

procedure TACLTreeListGroupViewInfo.Initialize(AData: TObject);
var
  LWidth: Integer;
begin
  inherited Initialize(AData);
  //#AI: to display the Title / ExpandButton in visible area always
  if AData <> nil then
  begin
    LWidth := Owner.ClientBounds.Width + Owner.ViewportX;
    if LWidth <> Bounds.Width then
      Calculate(LWidth, Bounds.Height);
  end;
end;

function TACLTreeListGroupViewInfo.StartFromEven: Boolean;
begin
  Result := FModernView;
end;

{ TACLTreeListNodeViewInfo }

procedure TACLTreeListNodeViewInfo.Calculate(AWidth, AHeight: Integer);
var
  LHasGridlineColor: Boolean;
begin
  LHasGridlineColor := SubClass.Style.GridColor.Value.IsValid;
  FHasHorzSeparators := (tlglHorzontal in OptionsNodes.GridLines) and LHasGridlineColor;
  FHasVertSeparators := (tlglVertical in OptionsNodes.GridLines) and LHasGridlineColor;

  inherited Calculate(AWidth, AHeight);

  FTextExtends[True] := GetContentOffsets;
  FTextExtends[False] := FTextExtends[True];

  CalculateExpandButtonRect;
  CalculateCheckBoxRect;
  CalculateImageRect;
end;

function TACLTreeListNodeViewInfo.CalculateAutoHeight: Integer;
begin
  SubClass.StylePrepareFont(MeasureCanvas);
  Result := GetContentOffsets.MarginsHeight +
    Max(acFontHeight(MeasureCanvas), GetImageSize.Height);
end;

function TACLTreeListNodeViewInfo.CalculateCellAutoWidth(
  ACanvas: TCanvas; ANode: TACLTreeListNode; AColumnIndex: Integer;
  AColumnViewInfo: TACLTreeListColumnViewInfo = nil): Integer;
var
  LText: string;
  LTextAlign: TAlignment;
begin
  Initialize(ANode);
  LText := ANode[AColumnIndex];
  SubClass.StylePrepareFont(ACanvas);
  SubClass.DoGetNodeCellDisplayText(ANode, AColumnIndex, LText);
  SubClass.DoGetNodeCellStyle(ACanvas.Font, ANode, GetColumnForViewInfo(AColumnViewInfo), LTextAlign);
  Result := acTextSize(ACanvas, LText).cx + CellTextExtends[AColumnViewInfo].MarginsWidth;
end;

function TACLTreeListNodeViewInfo.CalculateCellAutoWidth(
  ANode: TACLTreeListNode; AColumn: TACLTreeListColumn): Integer;
var
  AList: TACLTreeListNodeList;
begin
  AList := TACLTreeListNodeList.Create;
  try
    AList.Capacity := 1;
    AList.Add(ANode);
    Result := CalculateCellAutoWidth(AList, AColumn);
  finally
    AList.Free;
  end;
end;

function TACLTreeListNodeViewInfo.CalculateCellAutoWidth(
  ANodes: TACLTreeListNodeList; AColumn: TACLTreeListColumn): Integer;
var
  AColumnViewInfo: TACLTreeListColumnViewInfo;
begin
  if ColumnBarViewInfo.GetColumnViewInfo(AColumn, AColumnViewInfo) then
    Result := CalculateCellAutoWidth(ANodes, AColumn.Index, AColumnViewInfo)
  else
    Result := 0;
end;

function TACLTreeListNodeViewInfo.CalculateCellAutoWidth(
  ANodes: TACLTreeListNodeList; AColumnIndex: Integer; AColumnViewInfo: TACLTreeListColumnViewInfo = nil): Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to ANodes.Count - 1 do
    Result := Max(Result, CalculateCellAutoWidth(MeasureCanvas, ANodes[I], AColumnIndex, AColumnViewInfo));
end;

procedure TACLTreeListNodeViewInfo.CalculateCheckBoxRect;
begin
  FCheckBoxRect := PlaceLeftAlignedElement(SubClass.Style.CheckMark.FrameSize, SubClass.OptionsView.CheckBoxes);
end;

procedure TACLTreeListNodeViewInfo.CalculateExpandButtonRect;
begin
  if Owner.HasSubLevels then
    Inc(FTextExtends[True].Left, Owner.GetLevelIndent * Level);
  FExpandButtonRect := PlaceLeftAlignedElement(SubClass.Style.RowExpandButton.FrameSize, Owner.HasSubLevels);
end;

procedure TACLTreeListNodeViewInfo.CalculateImageRect;
var
  LCellRect: TRect;
  LSize: TSize;
begin
  LSize := GetImageSize;
  LCellRect := CellRect[0];
  LCellRect.CenterVert(LSize.cy);

  case OptionsNodes.ImageAlignment of
    taCenter:
      begin
        FImageRect := LCellRect;
        FImageRect.Content(CellTextExtends[nil]);
        FImageRect.CenterHorz(LSize.cx);
      end;

    taLeftJustify:
      begin
        FImageRect := LCellRect.Split(srLeft, FTextExtends[True].Left, LSize.cx);
        FTextExtends[True].Left := acElementRectIncludeOffset(ImageRect, SubClass.CurrentDpi).Right;
      end;

    taRightJustify:
      begin
        FImageRect := LCellRect.Split(srRight,
          LCellRect.Right - FTextExtends[True].Right, LSize.cx);
        FTextExtends[True].Right := LCellRect.Right -
          acElementRectIncludeOffset(ImageRect, SubClass.CurrentDpi).Left;
      end;
  end;
end;

procedure TACLTreeListNodeViewInfo.CalculateHitTest(const APoint, AOrigin: TPoint; AInfo: TACLHitTestInfo);
var
  LCellRect: TRect;
  LColumn: TACLTreeListColumnViewInfo;
  LColumnIndex: Integer;
  LHitTest: TACLTreeListHitTest absolute AInfo;
  I: Integer;
begin
  for I := 0 to CellCount - 1 do
  begin
    LColumn := CellColumnViewInfo[I];
    LCellRect := GetCellRect(LColumn);
    if LCellRect.Contains(APoint) then
    begin
      LHitTest.ColumnViewInfo := LColumn;

      if PtInRect(LCellRect.Split(CellTextExtends[LColumn]), APoint) then
        LHitTest.IsText := True
      else
        if I = 0 then
        begin
          if PtInRect(ImageRect, APoint) then
            LHitTest.IsImage := True
          else
            inherited CalculateHitTest(APoint - LCellRect.TopLeft, AOrigin, LHitTest);
        end;

      if AInfo.CalcHintData and SubClass.OptionsBehavior.CellHints and LHitTest.IsText then
      begin
        if LColumn <> nil then
          LColumnIndex := LColumn.AbsoluteIndex
        else
          LColumnIndex := 0;

        if CalculateCellAutoWidth(MeasureCanvas, Node, LColumnIndex, LColumn) > LCellRect.Width then
        begin
          LHitTest.HintData.Area := LCellRect + AOrigin;
          LHitTest.HintData.Text := Node[LColumnIndex];
          SubClass.StylePrepareFont(MeasureCanvas);
          LHitTest.HintData.Font := acFontToString(MeasureCanvas.Font);
          LHitTest.HintData.TextRect := LCellRect.Split(CellTextExtends[LColumn]) + AOrigin;
          LHitTest.HintData.TextRect.CenterVert(acFontHeight(MeasureCanvas));
        end;
      end;

      CalculateHitTestSubPart(APoint, AOrigin, LHitTest, LCellRect, LColumn);
      Break;
    end;
  end;
end;

procedure TACLTreeListNodeViewInfo.CalculateHitTestSubPart(
  const APoint, AOrigin: TPoint; AInfo: TACLHitTestInfo;
  const ACellRect: TRect; AColumn: TACLTreeListColumnViewInfo);
begin
  // do nothing
end;

function TACLTreeListNodeViewInfo.GetCellTextExtends(AColumn: TACLTreeListColumnViewInfo): TRect;
begin
  Result := FTextExtends[(AColumn = nil) or AColumn.IsFirst];
end;

function TACLTreeListNodeViewInfo.GetCheckBoxState: TACLButtonState;
begin
  if Node.CheckMarkEnabled then
    Result := SubClass.CalculateState(Node, cchtCheckable)
  else
    Result := absDisabled;
end;

function TACLTreeListNodeViewInfo.GetFocusRect: TRect;
var
  AViewInfo: TACLTreeListColumnViewInfo;
begin
  if ColumnBarViewInfo.GetColumnViewInfo(SubClass.FocusedColumn, AViewInfo) then
    Result := GetCellRect(AViewInfo)
  else
    Result := inherited GetFocusRect;
end;

function TACLTreeListNodeViewInfo.GetImageSize: TSize;
begin
  Result := acGetImageListSize(OptionsNodes.Images, SubClass.CurrentDpi);
end;

function TACLTreeListNodeViewInfo.HasFocusRect: Boolean;
begin
  Result := IsFocused and not Node.Selected;
end;

function TACLTreeListNodeViewInfo.IsCheckBoxEnabled: Boolean;
begin
  Result := Node.CheckMarkEnabled;
end;

function TACLTreeListNodeViewInfo.DoCustomDraw(ACanvas: TCanvas): Boolean;
begin
  Result := (Node <> nil) and SubClass.DoCustomDrawNode(ACanvas, Bounds, Node);
end;

procedure TACLTreeListNodeViewInfo.DoDraw(ACanvas: TCanvas);
var
  I: Integer;
  LBackColor: TAlphaColor;
  LBackRadius: Integer;
  LTextColor: TColor;
begin
  SubClass.StyleGetColors(FAltBackground, LBackColor, LTextColor, Node);
  LBackRadius := dpiApply(SubClass.Style.RowCornerRadius.Value, SubClass.CurrentDpi);

{$IFDEF MSWINDOWS} // Optimization: GDI+ is too slow
  if (LBackRadius = 0) and (LBackColor.A = 255) then
    acFillRect(ACanvas, Bounds, LBackColor.ToColor)
  else
{$ENDIF}
    acFillRect(ACanvas, Bounds, LBackColor, LBackRadius);

  if IsFocused and (SubClass.FocusedColumn <> nil) and SubClass.Focused then
    acFillRect(ACanvas, GetFocusRect, SubClass.Style.RowColorFocused.Value, LBackRadius);

  if HasHorzSeparators then
    SubClass.Style.DrawGridline(ACanvas, GetBottomSeparatorRect, mBottom);

  SubClass.StylePrepareFont(ACanvas);
  ACanvas.Font.Color := LTextColor;
  if not DoCustomDraw(ACanvas) then
  begin
    for I := 0 to CellCount - 1 do
      DoDrawCell(ACanvas, CellRect[I], CellColumnViewInfo[I]);
  end;
end;

procedure TACLTreeListNodeViewInfo.DoDrawCell(
  ACanvas: TCanvas; const R: TRect; AColumnViewInfo: TACLTreeListColumnViewInfo);
var
  LClipping: TRegionHandle;
begin
  if Node <> nil then
  begin
    if acStartClippedDraw(ACanvas, R, LClipping) then
    try
      DoDrawCellContent(ACanvas, R, AColumnViewInfo);
    finally
      acEndClippedDraw(ACanvas, LClipping);
    end;
  end;
  if HasVertSeparators and (AColumnViewInfo <> nil) and (mRight in AColumnViewInfo.Borders) then
    SubClass.Style.DrawGridline(ACanvas, R, mRight);
end;

procedure TACLTreeListNodeViewInfo.DoDrawCellContent(
  ACanvas: TCanvas; const R: TRect; AColumnViewInfo: TACLTreeListColumnViewInfo);
var
  LData: TACLTreeListNodeCustomDrawData;
begin
  LData.Init;
  LData.Bounds := R;
  LData.Node := Node;
  LData.NodeViewInfo := Self;
  LData.Column := GetColumnForViewInfo(AColumnViewInfo);
  LData.ColumnViewInfo := AColumnViewInfo;
  LData.Images := OptionsNodes.Images;
  LData.ValueIndex := 0;
  if Node <> nil then
    LData.ImageIndex := Node.ImageIndex;
  if AColumnViewInfo <> nil then
    LData.ValueIndex := AColumnViewInfo.AbsoluteIndex;
  if (Node = nil) or not SubClass.DoCustomDrawNodeCell(ACanvas, LData) then
  begin
    if (AColumnViewInfo = nil) or AColumnViewInfo.IsFirst then
    begin
      if ExpandButtonVisible then
        SubClass.Style.DrawRowExpandButton(ACanvas, ExpandButtonRect, Node.Expanded, Node.Selected);
      if not CheckBoxRect.IsEmpty then
        SubClass.Style.DrawCheckMark(ACanvas, CheckBoxRect, CheckBoxState, Node.CheckState);
      if not ImageRect.IsEmpty then
        DoDrawCellImage(ACanvas, LData, ImageRect);
    end;
    LData.Bounds := R.Split(CellTextExtends[AColumnViewInfo]);
    LData.Value := Node.Values[LData.ValueIndex];
    ACanvas.Brush.Style := bsClear;
    SubClass.DoGetNodeCellDisplayText(Node, LData.ValueIndex, LData.Value);
    SubClass.DoGetNodeCellStyle(ACanvas.Font, Node, LData.Column, LData.ValueAlignment);
    DoDrawCellValue(ACanvas, LData);
  end;
end;

procedure TACLTreeListNodeViewInfo.DoDrawCellImage(ACanvas: TCanvas;
  const AData: TACLTreeListNodeCustomDrawData; const ABounds: TRect);
begin
  acDrawImage(ACanvas, ABounds, AData.Images, AData.ImageIndex);
end;

procedure TACLTreeListNodeViewInfo.DoDrawCellValue(
  ACanvas: TCanvas; var AData: TACLTreeListNodeCustomDrawData);
var
  LHighlightFinish: Integer;
  LHighlightStart: Integer;
begin
  if not SubClass.DoCustomDrawNodeCellValue(ACanvas, AData) then
  begin
    if IsFocused and SubClass.GetHighlightBounds(AData.Value,
      AData.ValueIndex, LHighlightStart, LHighlightFinish)
    then
      acTextDrawHighlight(ACanvas,
        AData.Value, AData.Bounds, AData.ValueAlignment,
        taVerticalCenter, True, LHighlightStart, LHighlightFinish,
        SubClass.Style.IncSearchColor.AsColor,
        SubClass.Style.IncSearchColorText.AsColor)
    else
      acTextDraw(ACanvas, AData.Value, AData.Bounds, AData.ValueAlignment, taVerticalCenter, True);
  end;
end;

function TACLTreeListNodeViewInfo.CreateDragObject(
  const AHitTestInfo: TACLHitTestInfo): TACLCompoundControlDragObject;
begin
  Result := TACLTreeListNodeDragObject.Create(TACLTreeListHitTest(AHitTestInfo).Node);
end;

function TACLTreeListNodeViewInfo.GetBottomSeparatorRect: TRect;
begin
  Result := Bounds;
  Result.Top := Result.Bottom;
  Result.Height := 1;
end;

function TACLTreeListNodeViewInfo.GetCellColumnViewInfo(Index: Integer): TACLTreeListColumnViewInfo;
begin
  if ColumnBarViewInfo.ChildCount > 0 then
    Result := ColumnBarViewInfo.Children[Index]
  else
    Result := nil;
end;

function TACLTreeListNodeViewInfo.GetCellCount: Integer;
begin
  Result := Max(1, ColumnBarViewInfo.ChildCount);
end;

function TACLTreeListNodeViewInfo.GetCellRect(AIndex: Integer): TRect;
begin
  Result := GetCellRect(CellColumnViewInfo[AIndex]);
end;

function TACLTreeListNodeViewInfo.GetCellRect(AViewInfo: TACLTreeListColumnViewInfo): TRect;
begin
  Result := Bounds;
  if AViewInfo <> nil then
  begin
    Result.Left := AViewInfo.Bounds.Left - ColumnBarViewInfo.Bounds.Left;
    Result.Width := AViewInfo.Bounds.Width;
  end;
end;

function TACLTreeListNodeViewInfo.GetColumnBarViewInfo: TACLTreeListColumnBarViewInfo;
begin
  Result := Owner.ColumnBarViewInfo;
end;

function TACLTreeListNodeViewInfo.GetColumnForViewInfo(AColumnViewInfo: TACLTreeListColumnViewInfo): TACLTreeListColumn;
begin
  if AColumnViewInfo <> nil then
    Result := AColumnViewInfo.Column
  else
    Result := nil;
end;

function TACLTreeListNodeViewInfo.GetContentOffsets: TRect;
begin
  Result := dpiApply(SubClass.Style.RowContentOffsets.Value, SubClass.CurrentDpi);
end;

function TACLTreeListNodeViewInfo.GetNode: TACLTreeListNode;
begin
  Result := TACLTreeListNode(FData)
end;

function TACLTreeListNodeViewInfo.GetOptionsNodes: TACLTreeListOptionsViewNodes;
begin
  Result := SubClass.OptionsView.Nodes;
end;

function TACLTreeListNodeViewInfo.MeasureHeight: Integer;
begin
  Result := FHeight;
  if Node <> nil then
    SubClass.DoGetNodeHeight(Node, Result);
  if HasHorzSeparators then
    Inc(Result);
end;

procedure TACLTreeListNodeViewInfo.Initialize(AData: TObject);
begin
  inherited Initialize(AData);

  if Node <> nil then
  begin
    FExpandButtonVisible := Node.HasChildren;
    FAltBackground := False;
    Level := Node.Level;
  end
  else
    Level := 0;
end;

procedure TACLTreeListNodeViewInfo.Initialize(AData: TObject; AHeight, AFlags: Integer);
begin
  inherited Initialize(AData, AHeight - Ord(HasHorzSeparators), AFlags);
  FAltBackground := AFlags and $1 = $1;
end;

function TACLTreeListNodeViewInfo.PlaceLeftAlignedElement(const ASize: TSize; AVisible: Boolean): TRect;
begin
  Result := Bounds;
  Result.CenterVert(IfThen(AVisible, ASize.cy));
  Result := Result.Split(srLeft, FTextExtends[True].Left, IfThen(AVisible, ASize.cx));
  FTextExtends[True].Left := acElementRectIncludeOffset(Result, SubClass.CurrentDpi).Right;
end;

procedure TACLTreeListNodeViewInfo.SetLevel(AValue: Integer);
begin
  AValue := Max(AValue, 0);
  if FLevel <> AValue then
  begin
    FLevel := AValue;
    Calculate;
  end;
end;

{ TACLTreeListDropTargetViewInfo }

constructor TACLTreeListDropTargetViewInfo.Create(AOwner: TACLTreeListContentViewInfo);
begin
  inherited Create;
  FOwner := AOwner;
end;

procedure TACLTreeListDropTargetViewInfo.Calculate;
var
  LCell: TACLCompoundControlBaseContentCell;
  LExpandable: IACLExpandableObject;
  LNode: TACLTreeListNode;
  LTarget: TObject;
begin
  FBounds := NullRect;
  LTarget := DragAndDropController.DropTargetObject;
  if Owner.ViewItems.Find(LTarget, LCell) then
  begin
    FBounds := LCell.Bounds;
    if LCell.ViewInfo = Owner.NodeViewInfo then
    begin
      Owner.NodeViewInfo.Initialize(LCell.Data);
      FBounds.Left := Owner.NodeViewInfo.CheckBoxRect.Left;
    end;

    if DragAndDropController.DropTargetObjectInsertMode = dtimAfter then
    begin
      while Supports(LTarget, IACLExpandableObject, LExpandable) and LExpandable.Expanded do
      begin
        if LTarget is TACLTreeListGroup then
          LTarget := TACLTreeListGroup(LTarget).Links.Last
        else
          if Safe.Cast(LTarget, TACLTreeListNode, LNode) then
          begin
            if LNode.ChildrenCount > 0 then
              LTarget := LNode.Children[LNode.ChildrenCount - 1]
            else
              Break;
          end;
      end;
      if Owner.ViewItems.Find(LTarget, LCell) then
      begin
        FBounds.Bottom := LCell.Bounds.Bottom;
        FBounds.Top := LCell.Bounds.Top;
      end;
    end;

    CalculateBounds(FBounds);
  end;
end;

procedure TACLTreeListDropTargetViewInfo.CalculateBounds(const ACellBounds: TRect);
begin
  FBounds := ACellBounds;
  case DragAndDropController.DropTargetObjectInsertMode of
    dtimBefore:
      FBounds.Bottom := FBounds.Top;
    dtimAfter:
      FBounds.Top := FBounds.Bottom;
    dtimInto:
      Exit;
  end;
  FBounds.CenterVert(MeasureHeight);
end;

procedure TACLTreeListDropTargetViewInfo.Draw(ACanvas: TCanvas);
var
  LColor: TAlphaColor;
begin
  if not Bounds.IsEmpty then
  begin
    LColor := Owner.SubClass.Style.RowColorText.Value;
    if Bounds.Height > MeasureHeight then
      acDrawFrame(ACanvas, Bounds, LColor, MeasureHeight)
    else
      acFillRect(ACanvas, Bounds, LColor);
  end;
end;

function TACLTreeListDropTargetViewInfo.GetDragAndDropController: TACLTreeListDragAndDropController;
begin
  Result := FOwner.SubClass.DragAndDropController;
end;

procedure TACLTreeListDropTargetViewInfo.Invalidate;
begin
  Owner.SubClass.InvalidateRect(Bounds);
end;

function TACLTreeListDropTargetViewInfo.MeasureHeight: Integer;
begin
  Result := dpiApply(2, Owner.CurrentDpi);
end;

{ TACLTreeListContentViewInfo }

constructor TACLTreeListContentViewInfo.Create(AOwner: TACLCompoundControlSubClass);
begin
  inherited Create(AOwner);
  FMeasuredGroupHeight := -1;
  FMeasuredNodeHeight := -1;
  FAbsoluteVisibleNodes := TACLTreeListNodeList.Create;
  FDropTargetViewInfo := CreateDropTargetViewInfo;
  FColumnBarViewInfo := CreateColumnBarViewInfo;
  FGroupViewInfo := CreateGroupViewInfo;
  FNodeViewInfo := CreateNodeViewInfo;
  FViewItems := CreateViewItems;
end;

destructor TACLTreeListContentViewInfo.Destroy;
begin
  FreeAndNil(FDropTargetViewInfo);
  FreeAndNil(FAbsoluteVisibleNodes);
  FreeAndNil(FColumnBarViewInfo);
  FreeAndNil(FGroupViewInfo);
  FreeAndNil(FNodeViewInfo);
  FreeAndNil(FViewItems);
  inherited Destroy;
end;

function TACLTreeListContentViewInfo.CalculateHitTest(const AInfo: TACLHitTestInfo): Boolean;
begin
  Result := inherited CalculateHitTest(AInfo);
  if Result and (AInfo.HitObject = Self) then
  begin
    if not ColumnBarViewInfo.CalculateHitTest(AInfo) then
      ViewItems.CalculateHitTest(AInfo);
  end;
end;

function TACLTreeListContentViewInfo.CalculateScrollDelta(AObject: TObject;
  AMode: TACLScrollToMode; out ADelta: TPoint; AColumn: TACLTreeListColumn = nil): Boolean;
var
  ACell: TACLCompoundControlBaseContentCell;
  AColumnViewInfo: TACLTreeListColumnViewInfo;
begin
  Result := ViewItems.Find(AObject, ACell);
  if Result then
  begin
    if (AColumn = nil) or not ColumnBarViewInfo.GetColumnViewInfo(AColumn, AColumnViewInfo) then
      AColumnViewInfo := nil;
    ADelta := CalculateScrollDeltaCore(ACell, AMode, ViewItemsArea, AColumnViewInfo);
  end
  else
    ADelta := NullPoint;
end;

function TACLTreeListContentViewInfo.CalculateScrollDeltaCore(
  ACell: TACLCompoundControlBaseContentCell; AMode: TACLScrollToMode;
  const AArea: TRect; AColumn: TACLTreeListColumnViewInfo = nil): TPoint;
begin
  Result.Y := acCalculateScrollToDelta(ACell.Bounds.Top,
    ACell.Bounds.Bottom, AArea.Top, AArea.Bottom, AMode);
  if AColumn <> nil then
    Result.X := acCalculateScrollToDelta(AColumn.Bounds.Left,
      AColumn.Bounds.Right, AArea.Left, AArea.Right, TACLScrollToMode.MakeVisible)
  else
    Result.X := 0;
end;

function TACLTreeListContentViewInfo.IsObjectVisible(AObject: TObject; AColumn: TACLTreeListColumn = nil): Boolean;
var
  ADelta: TPoint;
begin
  Result := CalculateScrollDelta(AObject, TACLScrollToMode.MakeVisible, ADelta, AColumn) and (ADelta = NullPoint);
end;

procedure TACLTreeListContentViewInfo.ScrollByLines(ALines: Integer; ADirection: TACLMouseWheelDirection);
var
  AOffset: Integer;
begin
  while ALines > 0 do
  begin
    if ADirection = mwdDown then
      AOffset :=  GetLineDownOffset
    else
      AOffset := -GetLineUpOffset;

    ViewportY := ViewportY + AOffset;
    ViewItems.UpdateVisibleBounds;
    Dec(ALines);
  end;
end;

function TACLTreeListContentViewInfo.GetActualColumnBarHeight: Integer;
begin
  if OptionsView.Columns.Visible then
    Result := ColumnBarViewInfo.MeasureHeight
  else
    Result := 0;
end;

function TACLTreeListContentViewInfo.GetActualGroupHeight: Integer;
begin
  Result := OptionsView.GroupHeight;
  if Result = tlAutoHeight then
  begin
    if FMeasuredGroupHeight = -1 then
      FMeasuredGroupHeight := GroupViewInfo.CalculateAutoHeight;
    Result := FMeasuredGroupHeight;
  end
  else
    Result := dpiApply(Result, CurrentDpi);
end;

function TACLTreeListContentViewInfo.GetActualNodeHeight: Integer;
begin
  Result := OptionsView.Nodes.Height;
  if Result = tlAutoHeight then
  begin
    if FMeasuredNodeHeight = -1 then
      FMeasuredNodeHeight := NodeViewInfo.CalculateAutoHeight;
    Result := FMeasuredNodeHeight;
  end
  else
    Result := dpiApply(Result, CurrentDpi);
end;

procedure TACLTreeListContentViewInfo.LockViewItemsPlacement;
begin
  Inc(FLockViewItemsPlacement);
end;

procedure TACLTreeListContentViewInfo.UnlockViewItemsPlacement;
begin
  Dec(FLockViewItemsPlacement);
end;

procedure TACLTreeListContentViewInfo.CalculateContentCellViewInfo;
begin
  NodeViewInfo.Initialize(nil);
  NodeViewInfo.Calculate(FContentSize.cx, GetActualNodeHeight); // First, ref.TACLTreeListGroupViewInfo.CalculateCheckBox

  GroupViewInfo.Initialize(nil);
  GroupViewInfo.Calculate(FContentSize.cx, GetActualGroupHeight);
end;

procedure TACLTreeListContentViewInfo.CalculateContentLayout;
begin
  FContentSize.cx := Max(MeasureContentWidth, ViewItemsArea.Width);
  CalculateContentCellViewInfo;
  if FLockViewItemsPlacement = 0 then
    CalculateViewItemsPlace;
  FContentSize.cy := ViewItems.GetContentSize;
  ColumnBarViewInfo.Calculate(GetColumnBarBounds, [cccnLayout]);
  DropTargetViewInfo.Calculate;
end;

function TACLTreeListContentViewInfo.CalculateHasSubLevels: Boolean;
var
  I: Integer;
begin
  for I := 0 to SubClass.RootNode.ChildrenCount - 1 do
  begin
    if SubClass.RootNode.Children[I].HasChildren then
      Exit(True);
  end;
  Result := False;
end;

procedure TACLTreeListContentViewInfo.CalculateSubCells(const AChanges: TIntegerSet);
var
  R: TRect;
begin
  inherited CalculateSubCells(AChanges);

  ColumnBarViewInfo.Calculate(GetColumnBarBounds, AChanges);
  FClientBounds.Top := ColumnBarViewInfo.Bounds.Bottom;

  R := Bounds;
  R.Top := ClientBounds.Top;
  CalculateScrollBarsPosition(R);
end;

procedure TACLTreeListContentViewInfo.DoCalculate(AChanges: TIntegerSet);
begin
  inherited DoCalculate(AChanges);
  if cccnLayout in AChanges then
  begin
    FMeasuredGroupHeight := -1;
    FMeasuredNodeHeight := -1;
  end;
  if cccnViewport in AChanges then
    ViewItems.UpdateVisibleBounds;
end;

procedure TACLTreeListContentViewInfo.CalculateViewItemsPlace;
var
  LItem: TACLTreeListContentCell;
  LOffset, I: Integer;
begin
  LOffset := 0;
  for I := 0 to ViewItems.Count - 1 do
  begin
    LItem := TACLTreeListContentCell(ViewItems.List[I]);
    LItem.FTop := LOffset;
    LItem.FHeight := LItem.MeasureHeight;
    Inc(LOffset, LItem.Height);
  end;
  ViewItems.UpdateVisibleBounds;
end;

function TACLTreeListContentViewInfo.GetColumnBarBounds: TRect;
begin
  Result := Bounds;
  Result.Height := GetActualColumnBarHeight;
  if not OptionsView.Columns.AutoWidth then
  begin
    Result := Result.Split(srLeft, Result.Left - ViewportX, ContentSize.cx);
    Result.Right := Max(Result.Right, Bounds.Right);
  end;
end;

function TACLTreeListContentViewInfo.MeasureContentWidth: Integer;
begin
  if (ColumnBarViewInfo.ChildCount > 0) or not OptionsBehavior.AutoBestFit then
    Result := ColumnBarViewInfo.MeasureWidth
  else
    Result := NodeViewInfo.CalculateCellAutoWidth(SubClass.AbsoluteVisibleNodes, 0);
end;

function TACLTreeListContentViewInfo.CreateColumnBarViewInfo: TACLTreeListColumnBarViewInfo;
begin
  Result := TACLTreeListColumnBarViewInfo.Create(SubClass);
end;

function TACLTreeListContentViewInfo.CreateDropTargetViewInfo: TACLTreeListDropTargetViewInfo;
begin
  Result := TACLTreeListDropTargetViewInfo.Create(Self);
end;

function TACLTreeListContentViewInfo.CreateGroupViewInfo: TACLTreeListGroupViewInfo;
begin
  Result := TACLTreeListGroupViewInfo.Create(Self);
end;

function TACLTreeListContentViewInfo.CreateNodeViewInfo: TACLTreeListNodeViewInfo;
begin
  Result := TACLTreeListNodeViewInfo.Create(Self);
end;

function TACLTreeListContentViewInfo.CreateViewItems: TACLCompoundControlContentCellList;
begin
  Result := TACLCompoundControlContentCellList.Create(Self, TACLTreeListContentCell);
end;

function TACLTreeListContentViewInfo.GetLineDownOffset: Integer;
var
  LCell: TACLCompoundControlBaseContentCell;
begin
  if ViewItems.GetCell(ViewItems.FirstVisible, LCell) then
    Result := Max(0, LCell.Bounds.Bottom - ViewItemsArea.Top)
  else
    Result := 0;
end;

function TACLTreeListContentViewInfo.GetLineUpOffset: Integer;
var
  LCell: TACLCompoundControlBaseContentCell;
begin
  Result := 0;
  if ViewItems.GetCell(ViewItems.FirstVisible, LCell) then
    Result := Max(0, ViewItemsArea.Top - LCell.Bounds.Top);
  if (Result = 0) and ViewItems.GetCell(ViewItems.FirstVisible - 1, LCell) then
    Result := Max(0, ViewItemsArea.Top - LCell.Bounds.Top);
end;

function TACLTreeListContentViewInfo.GetScrollInfo(
  AKind: TScrollBarKind; out AInfo: TACLScrollInfo): Boolean;
begin
  Result := inherited;
  AInfo.LineSize := NodeViewInfo.MeasureHeight;
end;

procedure TACLTreeListContentViewInfo.PopulateViewItems(ANode: TACLTreeListNode);
var
  LAllowCollapseGroups: Boolean;
  LEven: Boolean;
  LFilterEvent: TACLTreeListNodeFilterEvent;
  LFilterProc: function (ANode: TACLTreeListNode): Boolean of object;

  procedure ProcessLevel(ANode: TACLTreeListNode);
  var
    I: Integer;
    LChild: TACLTreeListNode;
    LGroup: TACLTreeListGroup;
    LShow: Boolean;
  begin
    LGroup := nil;
    for I := 0 to ANode.ChildrenCount - 1 do
    begin
      LChild := ANode.Children[I];
      if Assigned(LFilterProc) and not LFilterProc(LChild) then
        Continue;
      if Assigned(LFilterEvent) then
      begin
        LShow := True;
        LFilterEvent(SubClass, LChild, LShow);
        if not LShow then Continue;
      end;
      if LGroup <> LChild.Group then
      begin
        LGroup := LChild.Group;
        ViewItems.Add(LGroup, GroupViewInfo);
        LEven := GroupViewInfo.StartFromEven;
      end;
      if (LGroup = nil) or LGroup.Expanded or not LAllowCollapseGroups then
      begin
        AbsoluteVisibleNodes.Add(LChild);
        ViewItems.Add(LChild, NodeViewInfo).Flags := Ord(LEven);
        LEven := not LEven;
        if LChild.Expanded then
          ProcessLevel(LChild);
      end;
    end;
  end;

begin
  LFilterEvent := SubClass.OnFilter;
  LAllowCollapseGroups := SubClass.OptionsBehavior.GroupsAllowCollapse;
  if (OptionsBehavior.IncSearchMode = ismFilter) and SubClass.IncSearch.Active then
    LFilterProc := SubClass.IncSearchContains
  else
    LFilterProc := nil;

  LEven := False;
  ProcessLevel(ANode);
end;

procedure TACLTreeListContentViewInfo.RecreateSubCells;
begin
  inherited;
  ViewItems.Count := 0;
  AbsoluteVisibleNodes.Count := 0;
  PopulateViewItems(SubClass.RootNode);
  FHasSubLevels := CalculateHasSubLevels;
end;

function TACLTreeListContentViewInfo.CreateDragObject(
  const AHitTestInfo: TACLHitTestInfo): TACLCompoundControlDragObject;
begin
  if ViewItems.Count > 0 then
    Result := TACLTreeListSelectionRectDragObject.Create(nil)
  else
    Result := nil;
end;

function TACLTreeListContentViewInfo.GetContentWidth: Integer;
begin
  Result := FContentSize.cx;
end;

function TACLTreeListContentViewInfo.GetViewItemsArea: TRect;
begin
  Result := FClientBounds;
end;

function TACLTreeListContentViewInfo.GetViewItemsOrigin: TPoint;
begin
  Result := Point(ViewItemsArea.Left - ViewportX, ViewItemsArea.Top - ViewportY);
end;

procedure TACLTreeListContentViewInfo.DoDrawCells(ACanvas: TCanvas);
begin
  ColumnBarViewInfo.Draw(ACanvas);
  DoDrawCellsCore(ACanvas);
  if not SelectionRect.IsEmpty then
  begin
    acDrawSelectionRect(ACanvas,
      SelectionRect + ViewItemsOrigin,
      SubClass.Style.SelectionRectColor.Value);
  end;
  DropTargetViewInfo.Draw(ACanvas);
end;

procedure TACLTreeListContentViewInfo.DoDrawCellsCore(ACanvas: TCanvas);
var
  LEven: Boolean;
  LRect: TRect;
begin
  ViewItems.Draw(ACanvas);
  // Fill left space
  LEven := False;
  LRect := TRect.Create(ViewItemsOrigin, ContentSize);
  if ViewItems.Count > 0 then
  begin
    LEven := ViewItems.Last.Flags and $1 <> $1;
    LRect.Top := ViewItems.Last.Bounds.Bottom;
  end;
  if LRect.Top < Bounds.Bottom then
  begin
    NodeViewInfo.Initialize(nil);
    LRect.Height := NodeViewInfo.MeasureHeight;
    while LRect.Top < Bounds.Bottom do
    begin
      NodeViewInfo.Draw(ACanvas, LRect, nil, Ord(LEven));
      LRect.Offset(0, LRect.Height);
      LEven := not LEven;
    end;
  end;
end;

function TACLTreeListContentViewInfo.GetFirstVisibleNode: TACLTreeListNode;
var
  ACell: TACLCompoundControlBaseContentCell;
begin
  if ViewItems.FindFirstVisible(ViewItems.FirstVisible, 1, TACLTreeListNode, ACell) then
    Result := TACLTreeListNode(ACell.Data)
  else
    Result := nil;
end;

function TACLTreeListContentViewInfo.GetLastVisibleNode: TACLTreeListNode;
var
  ACell: TACLCompoundControlBaseContentCell;
begin
  if ViewItems.FindFirstVisible(ViewItems.LastVisible, -1, TACLTreeListNode, ACell) then
    Result := TACLTreeListNode(ACell.Data)
  else
    Result := nil;
end;

function TACLTreeListContentViewInfo.GetLevelIndent: Integer;
begin
  Result := SubClass.Style.RowExpandButton.FrameWidth + dpiApply(acIndentBetweenElements, SubClass.CurrentDpi);
end;

function TACLTreeListContentViewInfo.GetOptionsBehavior: TACLTreeListOptionsBehavior;
begin
  Result := SubClass.OptionsBehavior;
end;

function TACLTreeListContentViewInfo.GetOptionsView: TACLTreeListOptionsView;
begin
  Result := SubClass.OptionsView;
end;

function TACLTreeListContentViewInfo.GetSubClass: TACLTreeListSubClass;
begin
  Result := TACLTreeListSubClass(inherited SubClass);
end;

procedure TACLTreeListContentViewInfo.SetSelectionRect(const AValue: TRect);
var
  LOrigin: TPoint;
begin
  if AValue <> FSelectionRect then
  begin
    LOrigin := ViewItemsOrigin;
    SubClass.InvalidateRect(FSelectionRect + LOrigin);
    FSelectionRect := AValue;
    SubClass.InvalidateRect(FSelectionRect + LOrigin);
  end;
end;

{ TACLTreeListViewInfo }

constructor TACLTreeListViewInfo.Create(AOwner: TACLCompoundControlSubClass);
begin
  inherited Create(AOwner);
  FContent := CreateContent;
end;

destructor TACLTreeListViewInfo.Destroy;
begin
  FreeAndNil(FContent);
  inherited Destroy;
end;

function TACLTreeListViewInfo.CalculateHitTest(const AInfo: TACLHitTestInfo): Boolean;
begin
  Result := inherited CalculateHitTest(AInfo) and Content.CalculateHitTest(AInfo);
end;

function TACLTreeListViewInfo.CreateContent: TACLTreeListContentViewInfo;
begin
  Result := TACLTreeListContentViewInfo.Create(SubClass);
end;

function TACLTreeListViewInfo.GetContentBounds: TRect;
begin
  Result := Bounds;
  Result.Content(BorderWidths, Borders);
end;

procedure TACLTreeListViewInfo.DoCalculate(AChanges: TIntegerSet);
begin
  Content.Calculate(GetContentBounds, AChanges);
end;

procedure TACLTreeListViewInfo.DoDraw(ACanvas: TCanvas);
begin
  SubClass.Style.DrawBackground(ACanvas, Bounds, Borders);
  Content.Draw(ACanvas);
end;

function TACLTreeListViewInfo.GetBorders: TACLBorders;
begin
  Result := SubClass.OptionsView.Borders;
end;

function TACLTreeListViewInfo.GetBorderWidths: TRect;
begin
  Result := acBorderOffsets;
end;

{ TACLTreeListHitTest }

function TACLTreeListHitTest.HasAction: Boolean;
begin
  Result := IsCheckable or IsExpandable or IsResizable;
end;

function TACLTreeListHitTest.GetColumn: TACLTreeListColumn;
var
  AViewInfo: TACLTreeListColumnViewInfo;
begin
  Result := TObject(Data['Column']) as TACLTreeListColumn;
  if Result = nil then
  begin
    AViewInfo := GetColumnViewInfo;
    if AViewInfo <> nil then
      Result := AViewInfo.Column;
  end;
end;

function TACLTreeListHitTest.GetColumnViewInfo: TACLTreeListColumnViewInfo;
begin
  if HitAtNode then
    Result := TObject(Data['ColumnViewInfo']) as TACLTreeListColumnViewInfo
  else
    Result := HitObject as TACLTreeListColumnViewInfo;
end;

function TACLTreeListHitTest.GetHitAtColumn: Boolean;
begin
  Result := HitObject is TACLTreeListColumnViewInfo;
end;

function TACLTreeListHitTest.GetHitAtColumnBar: Boolean;
begin
  Result := HitObject is TACLTreeListColumnBarViewInfo;
end;

function TACLTreeListHitTest.GetHitAtContentArea: Boolean;
begin
  Result := HitObject is TACLTreeListContentViewInfo;
end;

function TACLTreeListHitTest.GetHitAtGroup: Boolean;
begin
  Result := HitObject is TACLTreeListGroup;
end;

function TACLTreeListHitTest.GetHitAtNode: Boolean;
begin
  Result := HitObject is TACLTreeListNode;
end;

function TACLTreeListHitTest.GetGroup: TACLTreeListGroup;
begin
  Result := TACLTreeListGroup(HitObject);
end;

function TACLTreeListHitTest.GetNode: TACLTreeListNode;
begin
  Result := TACLTreeListNode(HitObject);
end;

procedure TACLTreeListHitTest.SetColumn(const Value: TACLTreeListColumn);
begin
  Data['Column'] := Value;
end;

procedure TACLTreeListHitTest.SetColumnViewInfo(AViewInfo: TACLTreeListColumnViewInfo);
begin
  if HitAtNode then
    Data['ColumnViewInfo'] := AViewInfo
  else
    raise EInvalidOperation.Create(ClassName);
end;

{ TACLTreeListEditingController }

destructor TACLTreeListEditingController.Destroy;
begin
  Close;
  TACLMainThread.Unsubscribe(Self);
  inherited Destroy;
end;

function TACLTreeListEditingController.IsEditing: Boolean;
begin
  Result := Edit <> nil;
end;

function TACLTreeListEditingController.IsEditing(
  AItemIndex, AColumnIndex: Integer): Boolean;
begin
  Result := IsEditing and
    (FParams.ColumnIndex = AColumnIndex) and
    (FParams.RowIndex = AItemIndex);
end;

function TACLTreeListEditingController.IsEditing(
  ANode: TACLTreeListNode; AColumn: TACLTreeListColumn = nil): Boolean;
begin
  Result := IsEditing and
    ((ANode.AbsoluteVisibleIndex = FParams.RowIndex) and
    ((AColumn = nil) or (AColumn.Index = FParams.ColumnIndex)));
end;

function TACLTreeListEditingController.IsLocked: Boolean;
begin
  Result := FLockCount > 0;
end;

function TACLTreeListEditingController.IsModified: Boolean;
begin
  Result := IsEditing and (Value <> EditIntf.InplaceGetValue);
end;

procedure TACLTreeListEditingController.Apply;
begin
  if IsEditing then
    HandlerApply(Edit);
  FreeAndNil(FDelayedStart);
end;

procedure TACLTreeListEditingController.Cancel;
begin
  FreeAndNil(FDelayedStart);
  if IsEditing then Close;
end;

procedure TACLTreeListEditingController.Close(
  AChanges: TIntegerSet = []; AAccepted: Boolean = False);
begin
  FreeAndNil(FDelayedStart);
  if IsEditing and not IsLocked then
  begin
    FEditIntf := nil;
    if csDestroying in SubClass.ComponentState then
    begin
      FreeAndNil(FEdit);
      Exit;
    end;
    TACLMainThread.RunPostponed(FEdit.Free, Self);
    FEdit := nil;

    if AAccepted then // Sent notification after closing the editor to re-sort and re-group the list
      SubClass.NodeValuesChanged(FParams.ColumnIndex);
    if not (cccnViewport in AChanges) then
      SubClass.MakeVisible(SubClass.FocusedNode);
    if SubClass.Focused then // оно проверяет не только себя, но и Inner-ы
      SubClass.SetFocus;
  end;
end;

procedure TACLTreeListEditingController.HandlerApply(Sender: TObject);
begin
  HandlerApply(Sender, []);
end;

procedure TACLTreeListEditingController.HandlerApply(Sender: TObject; AChanges: TIntegerSet);
var
  LValue: string;
begin
  if not IsLocked and (Edit <> nil) then
  try
    Inc(FLockCount);
    try
      LValue := EditIntf.InplaceGetValue;
      SubClass.DoEditing(FParams.RowIndex, FParams.ColumnIndex, LValue);
      Value := LValue;
      SubClass.DoEdited(FParams.RowIndex, FParams.ColumnIndex);
    finally
      Dec(FLockCount);
    end;
  finally
    Close(AChanges, True);
  end;
end;

procedure TACLTreeListEditingController.HandlerKeyDown(
  Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Sender = Edit then
  begin
    SubClass.DoEditKeyDown(Key, Shift);
    case Key of
      vkEscape:
        HandlerCancel(Sender);
      vkReturn:
        HandlerApply(Sender);
      vkUp, vkDown:
        if not ((Edit is TControl) and (TControl(Edit).Perform(WM_GETDLGCODE, 0, 0) and DLGC_WANTARROWS <> 0)) then
        begin
          HandlerApply(Sender);
          SubClass.KeyDown(Key, Shift);
          SubClass.KeyUp(Key, Shift);
        end;
    end;
  end;
end;

procedure TACLTreeListEditingController.HandlerCancel(Sender: TObject);
begin
  Close;
end;

procedure TACLTreeListEditingController.HandlerDelayedStart(Sender: TObject);
begin
  Start(FDelayedStartData.Key, FDelayedStartData.Value, False);
end;

procedure TACLTreeListEditingController.InitializeParams(
  ANode: TACLTreeListNode; AColumn: TACLTreeListColumn = nil);
var
  LColumnViewInfo: TACLTreeListColumnViewInfo;
  LColumnVisibleIndex: Integer;
  LContentCell: TACLCompoundControlBaseContentCell;
begin
  FParams.Reset;
  if AColumn <> nil then
    FParams.ColumnIndex := AColumn.Index;
  FParams.RowIndex := ANode.AbsoluteVisibleIndex;
  FParams.OnApply := HandlerApply;
  FParams.OnKeyDown := HandlerKeyDown;
  FParams.OnCancel := HandlerCancel;
  FParams.Parent := SubClass.Container.GetControl;

  if not ContentViewInfo.ViewItems.Find(ANode, LContentCell) then
    raise EACLTreeListException.Create(sErrorCannotEditHiddenCell);

  LColumnViewInfo := nil;
  LColumnVisibleIndex := 0;
  if AColumn <> nil then
  begin
    if ContentViewInfo.ColumnBarViewInfo.GetColumnViewInfo(AColumn, LColumnViewInfo) then
      LColumnVisibleIndex := LColumnViewInfo.VisibleIndex
    else
      raise EACLTreeListException.Create(sErrorCannotEditHiddenCell);
  end;

  ContentViewInfo.NodeViewInfo.Initialize(ANode);
  FParams.Bounds := ContentViewInfo.NodeViewInfo.CellRect[LColumnVisibleIndex];
  FParams.Bounds.Offset(LContentCell.Bounds.TopLeft);
  if ContentViewInfo.NodeViewInfo.HasVertSeparators then
    Dec(FParams.Bounds.Right);
  FParams.TextBounds := FParams.Bounds;
  FParams.TextBounds.Content(ContentViewInfo.NodeViewInfo.CellTextExtends[LColumnViewInfo]);
end;

function TACLTreeListEditingController.GetContentViewInfo: TACLTreeListContentViewInfo;
begin
  Result := SubClass.ViewInfo.Content;
end;

function TACLTreeListEditingController.GetSubClass: TACLTreeListSubClass;
begin
  Result := TACLTreeListSubClass(inherited SubClass);
end;

function TACLTreeListEditingController.GetValue: string;
begin
  Result := SubClass.AbsoluteVisibleNodes[FParams.RowIndex].Values[FParams.ColumnIndex];
end;

procedure TACLTreeListEditingController.SetValue(const AValue: string);
begin
  SubClass.AbsoluteVisibleNodes[FParams.RowIndex].Values[FParams.ColumnIndex] := AValue;
end;

procedure TACLTreeListEditingController.Start(
  ANode: TACLTreeListNode; AColumn: TACLTreeListColumn; ADelayed: Boolean);
begin
  Cancel;

  if ANode = nil then
    Exit;
  if ADelayed then
  begin
    FDelayedStartData := TDelayedStartData.Create(ANode, AColumn);
    FDelayedStart := TACLTimer.CreateEx(HandlerDelayedStart, GetDoubleClickTime);
    FDelayedStart.Enabled := True;
    Exit;
  end;

  Inc(FLockCount);
  try
    Application.CancelHint;
    SubClass.FocusedColumn := AColumn;
    InitializeParams(ANode, AColumn);
    if SubClass.CreateInplaceEdit(FParams, FEdit) then
    begin
      if Supports(FEdit, IACLInplaceControl, FEditIntf) then
      begin
        EditIntf.InplaceSetValue(Value);
        EditIntf.InplaceSetFocus;
      end
      else
        Cancel;
    end;
  finally
    Dec(FLockCount);
  end;
end;

procedure TACLTreeListEditingController.ProcessChanges(AChanges: TIntegerSet);
begin
  FreeAndNil(FDelayedStart);
  if IsEditing then
  begin
    if ApplyOnClose then
      HandlerApply(Edit, AChanges)
    else
      Close(AChanges)
  end;
end;

{ TACLTreeListDragAndDropController }

destructor TACLTreeListDragAndDropController.Destroy;
begin
  FreeAndNil(FDropTarget);
  inherited Destroy;
end;

procedure TACLTreeListDragAndDropController.DoBeforeDragStarted;
begin
  SubClass.EditingController.Close;
  inherited;
end;

procedure TACLTreeListDragAndDropController.ProcessChanges(AChanges: TIntegerSet);
begin
  inherited ProcessChanges(AChanges);
  if tlcnSettingsDropTarget in AChanges then
  begin
    if not IsActive then
      UpdateDropTarget(nil);
  end;
end;

procedure TACLTreeListDragAndDropController.Removing(AObject: TObject);
begin
  if not IsDropping then
    Cancel;
  if DropTargetObject = AObject then
    FDropTargetObject := nil;
end;

function TACLTreeListDragAndDropController.UpdateDropInfo(
  AObject: TObject; AMode: TACLTreeListDropTargetInsertMode): Boolean;
begin
  Result := (AObject <> FDropTargetObject) or (AMode <> FDropTargetObjectInsertMode);
  if Result then
  begin
    DropTargetViewInfo.Invalidate;
    FDropTargetObjectInsertMode := AMode;
    FDropTargetObject := AObject;
    DropTargetViewInfo.Calculate;
    DropTargetViewInfo.Invalidate;
  end;
end;

function TACLTreeListDragAndDropController.CreateDefaultDropTarget: TACLDropTarget;
begin
  if SubClass.OptionsBehavior.DropTarget then
    Result := TACLTreeListDropTarget.Create(SubClass)
  else
    Result := nil;
end;

function TACLTreeListDragAndDropController.GetDropTargetViewInfo: TACLTreeListDropTargetViewInfo;
begin
  Result := SubClass.ViewInfo.Content.DropTargetViewInfo;
end;

function TACLTreeListDragAndDropController.GetSubClass: TACLTreeListSubClass;
begin
  Result := TACLTreeListSubClass(inherited SubClass);
end;

{ TACLTreeListSortByList }

procedure TACLTreeListSortByList.Notify(
  const Item: TACLTreeListColumn; Action: TCollectionNotification);
begin
  if Action = cnRemoved then
    TACLTreeListColumnAccess(Item).FSortDirection := sdDefault;
end;

{ TACLTreeListSorter }

constructor TACLTreeListSorter.Create(ASubClass: TACLTreeListSubClass);
begin
  inherited Create;
  FSubClass := ASubClass;
  FSortBy := TACLTreeListSortByList.Create(False);
  FGroupBy := TACLTreeListColumnList.Create(False);
end;

destructor TACLTreeListSorter.Destroy;
begin
  FreeAndNil(FGroupBy);
  FreeAndNil(FSortBy);
  inherited Destroy;
end;

function TACLTreeListSorter.IsGroupedByColumn(AColumnIndex: Integer): Boolean;
begin
  Result := IsCustomGroupping or (GroupBy.Count > 0) and ((AColumnIndex = -1) or
    SubClass.Columns.IsValid(AColumnIndex) and (SubClass.Columns[AColumnIndex].GroupByIndex >= 0));
end;

function TACLTreeListSorter.IsSortedByColumn(AColumnIndex: Integer): Boolean;
begin
  Result := IsCustomSorting or (SortBy.Count > 0) and ((AColumnIndex = -1) or
    SubClass.Columns.IsValid(AColumnIndex) and (SubClass.Columns[AColumnIndex].SortByIndex >= 0));
end;

procedure TACLTreeListSorter.Sort(ARegroup: Boolean);
begin
  if SubClass.EditingController.IsEditing then
    Exit;
  if RootNode.HasChildren and RootNode.ChildrenLoaded then
  begin
    if ARegroup and (IsGroupMode or (Groups.Count > 0)) or AreSortingParametersDefined then
    begin
      SubClass.DoSorting;
      try
        SubClass.BeginUpdate;
        try
          RootNode.ChildrenNeeded;

          if ARegroup then
            UpdateGroups;

          SortNodes(TACLTreeListNodeAccess(RootNode).FSubNodes);

          if IsGroupMode then
          begin
            // do not change the order
            UpdateGroupsLinksOrder;
            Groups.SortByNodeIndex;
            ReorderNodesByGroupsPosition;
          end;

          SubClass.Changed([cccnStruct]);
        finally
          SubClass.EndUpdate;
        end;
      finally
        SubClass.DoSorted;
      end;
    end;
  end;
end;

class function TACLTreeListSorter.CompareByColumn(
  const ALeft, ARight: TACLTreeListNode; AColumn: TACLTreeListColumn): Integer;
begin
  Result := CompareByColumn(ALeft, ARight, AColumn.Index, AColumn.CompareMode, AColumn.SortDirection);
end;

class function TACLTreeListSorter.CompareByColumn(const ALeft, ARight: TACLTreeListNode;
  AColumnIndex: Integer; ACompareMode: TACLTreeListCompareMode; ASortDirection: TACLSortDirection): Integer;
var
  ATmp1, ATmp2: Integer;
begin
  case ACompareMode of
    tlcmSmart:
      Result := acLogicalCompare(ALeft.Values[AColumnIndex], ARight.Values[AColumnIndex]);

    tlcmInteger:
      begin
        Val(ALeft.Values[AColumnIndex], ATmp1, Result);
        Val(ARight.Values[AColumnIndex], ATmp2, Result);
        Result := ATmp1 - ATmp2;
      end;

  else
    Result := acCompareStrings(ALeft.Values[AColumnIndex], ARight.Values[AColumnIndex], False);
  end;
  if ASortDirection = sdDescending then
    Result := -Result;
end;

function TACLTreeListSorter.GetGroupName(ANode: TACLTreeListNode): string;
var
  ABuilder: TACLStringBuilder;
  I: Integer;
begin
  if IsCustomGroupping then
  begin
    Result := EmptyStr;
    SubClass.OnGetNodeGroup(SubClass, ANode, Result);
    Exit;
  end;

  if GroupBy.Count = 0 then
    Exit('');
  if GroupBy.Count = 1 then
    Exit(ANode.Values[GroupBy.List[0].Index]);

  ABuilder := TACLStringBuilder.Get;
  try
    for I := 0 to GroupBy.Count - 1 do
    begin
      if I > 0 then
        ABuilder.Append(' / ');
      ABuilder.Append(ANode.Values[GroupBy.List[I].Index]);
    end;
    Result := ABuilder.ToString;
  finally
    ABuilder.Release;
  end;
end;

function TACLTreeListSorter.IsCustomGroupping: Boolean;
begin
  Result := Assigned(SubClass.OnGetNodeGroup)
end;

function TACLTreeListSorter.IsGroupMode: Boolean;
begin
  Result := SubClass.OptionsBehavior.Groups and (IsCustomGroupping or (GroupBy.Count > 0));
end;

procedure TACLTreeListSorter.ReorderNodesByGroupsPosition;
var
  LGroup: TACLTreeListGroup;
  LList: TACLTreeListNodeList;
  I, J: Integer;
begin
  LList := TACLTreeListNodeAccess(SubClass.RootNode).FSubNodes;
  if (LList <> nil) and IsGroupMode then
  begin
    LList.Count := 0;
    for I := 0 to Groups.Count - 1 do
    begin
      LGroup := Groups.List[I];
      for J := 0 to LGroup.Links.Count - 1 do
        LList.Add(LGroup.Links.List[J]);
    end;
  end;
end;

procedure TACLTreeListSorter.UpdateGroups;
var
  LChildNode: TACLTreeListNodeAccess;
  LChildNodeGroupName: string;
  LChildren: TACLTreeListNodeList;
  LGroups: TACLTreeListGroups;
  I: Integer;
begin
  LChildren := TACLTreeListNodeAccess(RootNode).FSubNodes;
  if LChildren = nil then
    Exit;

  if IsGroupMode then
  begin
    LGroups := SubClass.Groups;
    for I := 0 to LChildren.Count - 1 do
    begin
      LChildNode := TACLTreeListNodeAccess(LChildren.List[I]);
      LChildNodeGroupName := GetGroupName(LChildNode);
      if (LChildNode.Group = nil) or (LChildNodeGroupName <> LChildNode.Group.Caption) then
        LChildNode.SetGroup(LGroups.Add(LChildNodeGroupName));
    end;
  end
  else
  begin
    Groups.ClearLinks; // just for performance reasons
    for I := 0 to LChildren.Count - 1 do
      TACLTreeListNodeAccess(LChildren.List[I]).SetGroup(nil);
  end;
end;

procedure TACLTreeListSorter.UpdateGroupsLinksOrder;
var
  LChildNode: TACLTreeListNodeAccess;
  LChildren: TACLTreeListNodeList;
  LGroup: TACLTreeListGroup;
  I: Integer;
begin
  Groups.ClearLinks; // just for performance reasons
  LChildren := TACLTreeListNodeAccess(RootNode).FSubNodes;
  if LChildren <> nil then
    for I := 0 to LChildren.Count - 1 do
    begin
      LChildNode := TACLTreeListNodeAccess(LChildren.List[I]);
      LGroup := LChildNode.Group;
      LChildNode.SetGroup(nil);
      LChildNode.SetGroup(LGroup);
    end;
end;

function TACLTreeListSorter.Compare(const ALeft, ARight: TACLTreeListNode): Integer;
var
  I: Integer;
begin
  Result := 0;
  if IsCustomSorting then
    SubClass.OnCompare(SubClass, ALeft, ARight, Result)
  else
    for I := 0 to SortBy.Count - 1 do
    begin
      Result := CompareByColumn(ALeft, ARight, SortBy[I]);
      if Result <> 0 then
        Break;
    end;

  if Result = 0 then
    Result := TACLTreeListNodeAccess(ALeft).FSortData - TACLTreeListNodeAccess(ARight).FSortData;
end;

function TACLTreeListSorter.IsCustomSorting: Boolean;
begin
  Result := Assigned(SubClass.OnCompare);
end;

function TACLTreeListSorter.AreSortingParametersDefined: Boolean;
begin
  Result := IsCustomSorting or (SortBy.Count > 0);
end;

procedure TACLTreeListSorter.SortNodes(ANodeList: TACLTreeListNodeList);
var
  I: Integer;
begin
  if (ANodeList <> nil) and AreSortingParametersDefined then
  begin
    ANodeList.InitSortData;

    TACLMultithreadedListSorter.Sort(ANodeList,
      function (const Item1, Item2: Pointer): Integer
      begin
        Result := Compare(TACLTreeListNode(Item1), TACLTreeListNode(Item2));
      end,
      SubClass.OptionsBehavior.SortingUseMultithreading);

    for I := 0 to ANodeList.Count - 1 do
      SortNodes(TACLTreeListNodeAccess(ANodeList.List[I]).FSubNodes);
  end;
end;

function TACLTreeListSorter.GetGroups: TACLTreeListGroups;
begin
  Result := SubClass.Groups;
end;

function TACLTreeListSorter.GetRootNode: TACLTreeListNode;
begin
  Result := SubClass.RootNode;
end;

{ TACLTreeListDropTarget }

constructor TACLTreeListDropTarget.Create(ASubClass: TACLTreeListSubClass);
begin
  inherited Create(nil);
  FSubClass := ASubClass;
  Target := ASubClass.Container.GetControl;
end;

destructor TACLTreeListDropTarget.Destroy;
begin
  FreeAndNil(FAutoExpandTimer);
  inherited;
end;

procedure TACLTreeListDropTarget.DoDrop(Shift: TShiftState; const ScreenPoint: TPoint; Action: TACLDropAction);
begin
  DragAndDropController.IsDropping := True;
  try
    DoDropCore(Action);
  finally
    DragAndDropController.IsDropping := False;
  end;
end;

procedure TACLTreeListDropTarget.DoDropCore(Action: TACLDropAction);
begin
  SubClass.DoDrop(Self, Action,
    DragAndDropController.DropTargetObject as TACLTreeListNode,
    DragAndDropController.DropTargetObjectInsertMode);
end;

procedure TACLTreeListDropTarget.DoEnter;
begin
  FAutoExpandTimer := TACLTimer.CreateEx(AutoExpandTimerHandler);
end;

procedure TACLTreeListDropTarget.DoLeave;
begin
  FreeAndNil(FAutoExpandTimer);
  DragAndDropController.UpdateDropInfo(nil, dtimInto);
end;

procedure TACLTreeListDropTarget.DoOver(Shift: TShiftState;
  const ScreenPoint: TPoint; var Hint: string; var Allow: Boolean; var Action: TACLDropAction);
var
  LMode: TACLTreeListDropTargetInsertMode;
  LObject: TObject;
begin
  Allow := False;
  if SubClass.OptionsBehavior.DragSorting or not DragAndDropController.IsActive then
  begin
    CheckContentScrolling(ScreenToClient(ScreenPoint));
    LObject := nil;
    LMode := dtimInto;
    SubClass.UpdateHitTest(Shift);
    Allow := CalculateDropTarget(LObject, LMode);

    if Allow and not DragAndDropController.IsActive then
      SubClass.DoDropOver(Self, Action, LObject, LMode, Allow);
    if DragAndDropController.UpdateDropInfo(LObject, LMode) then
    begin
      if AutoExpandTimer <> nil then
        AutoExpandTimer.Restart;
    end;
  end;
end;

procedure TACLTreeListDropTarget.DoScroll(
  ALines: Integer; ADirection: TACLMouseWheelDirection; const P: TPoint);
begin
  ContentViewInfo.ScrollByLines(ALines, ADirection);
end;

function TACLTreeListDropTarget.CalculateDropTarget(
  var AObject: TObject; var AMode: TACLTreeListDropTargetInsertMode): Boolean;
var
  LCell: TACLCompoundControlBaseContentCell;
  LNode: TACLTreeListNode absolute AObject;
begin
  if HitTest.HitAtNode then
  begin
    AMode := dtimAfter;
    AObject := HitTest.HitObject;
    if ContentViewInfo.ViewItems.Find(AObject, LCell) then
    begin
      if HitTest.Point.Y < LCell.Bounds.CenterPoint.Y then
        AMode := dtimBefore;
      if CanChangeNodeLevel then
      begin
        NodeViewInfo.Initialize(AObject);
        if HitTest.Point.X > LCell.Bounds.Left + NodeViewInfo.CellTextExtends[nil].Left + 2 * LCell.Bounds.Height then
          AMode := dtimInto
        else

        if LNode.Expanded and LNode.HasChildren then
        begin
          // Если узел под мышкой раскрыт, то вставку "после него" заменяем на "вставку в него".
          // Иначе при движении мышкой подсветка скачет туда-сюда, что хреново с т.ч. UX
          if AMode = dtimAfter then
            AMode := dtimInto;
        end
        else
          // Даём возможность вытащить последний узел на уровень выше
          while not LNode.IsTopLevel do
          begin
            if HitTest.Point.X > LCell.Bounds.Left + NodeViewInfo.CheckBoxRect.Left then
              Break; // мышь в пределах узла, на уровень выше не поднимаемся
            if HitTest.HitObject <> LNode.Parent.LastVisible then
              Break; // узел перестал быть последним в списке, выше подниматься нельзя
            AObject := LNode.Parent;
            NodeViewInfo.Initialize(AObject);
          end;
      end;
    end;
    Exit(True);
  end;

  if HitTest.HitAtContentArea then
  begin
    AMode := dtimAfter;
    AObject := nil;
    Exit(True);
  end;

  Result := False;
end;

function TACLTreeListDropTarget.CanChangeNodeLevel: Boolean;
begin
  Result := SubClass.OptionsBehavior.DropTargetAllowCreateLevel;
end;

function TACLTreeListDropTarget.GetTargetClientRect: TRect;
begin
  Result := ContentViewInfo.ClientBounds;
end;

function TACLTreeListDropTarget.ScreenToClient(const P: TPoint): TPoint;
begin
  Result := SubClass.ScreenToClient(P);
end;

procedure TACLTreeListDropTarget.AutoExpandTimerHandler(Sender: TObject);
var
  LExpandable: IACLExpandableObject;
begin
  AutoExpandTimer.Enabled := False;
  if Supports(DragAndDropController.DropTargetObject, IACLExpandableObject, LExpandable) then
    LExpandable.Expanded := True;
end;

function TACLTreeListDropTarget.GetContentViewInfo: TACLTreeListContentViewInfo;
begin
  Result := SubClass.ViewInfo.Content;
end;

function TACLTreeListDropTarget.GetDragAndDropController: TACLTreeListDragAndDropController;
begin
  Result := SubClass.DragAndDropController;
end;

function TACLTreeListDropTarget.GetHitTest: TACLTreeListHitTest;
begin
  Result := SubClass.HitTest;
end;

function TACLTreeListDropTarget.GetNodeViewInfo: TACLTreeListNodeViewInfo;
begin
  Result := ContentViewInfo.NodeViewInfo;
end;

{ TACLTreeListCustomDragSortingDropTarget }

procedure TACLTreeListCustomDragSortingDropTarget.DoDropCore(Action: TACLDropAction);
begin
  SubClass.BeginLongOperation;
  SubClass.BeginUpdate;
  try
    DoDropObjects;
    SubClass.DoDragSorting;
  finally
    SubClass.EndUpdate;
    SubClass.EndLongOperation;
  end;
end;

{ TACLTreeListGroupDragSortingDropTarget }

constructor TACLTreeListGroupDragSortingDropTarget.Create(ASubClass: TACLTreeListSubClass);
begin
  inherited Create(ASubClass);
  FSelection := TACLListOf<TACLTreeListGroup>.Create;
  PopulateSelection;
end;

destructor TACLTreeListGroupDragSortingDropTarget.Destroy;
begin
  FreeAndNil(FSelection);
  inherited Destroy;
end;

function TACLTreeListGroupDragSortingDropTarget.CalculateDropTarget(
  var AObject: TObject; var AMode: TACLTreeListDropTargetInsertMode): Boolean;
var
  ACell: TACLCompoundControlBaseContentCell;
  AGroup: TACLTreeListGroup;
begin
  Result := False;

  AGroup := nil;
  if HitTest.HitAtNode then
    AGroup := HitTest.Node.TopLevel.Group;
  if HitTest.HitAtGroup then
    AGroup := HitTest.Group;

  if (AGroup <> nil) and (Selection.IndexOf(AGroup) < 0) and ContentViewInfo.ViewItems.Find(AGroup, ACell) then
  begin
    AObject := AGroup;
    AMode := dtimBefore;

    if HitTest.Point.Y > ACell.Bounds.Bottom then
    begin
      if AGroup.Expanded then
      begin
        AObject := AGroup.NextSibling;
        if AObject = nil then
        begin
          AObject := AGroup.Links.Last;
          AMode := dtimAfter;
        end;
      end
      else
        AMode := dtimAfter;
    end;

    if AObject is TACLTreeListGroup then
    begin
      Result := Selection.IndexOf(TACLTreeListGroup(AObject)) < 0;
      if AMode = dtimBefore then
        Result := Result and (Selection.IndexOf(TACLTreeListGroup(AObject).PrevSibling) < 0)
      else
        Result := Result and (Selection.IndexOf(TACLTreeListGroup(AObject).NextSibling) < 0);
    end
    else
      Result := True;
  end;
end;

procedure TACLTreeListGroupDragSortingDropTarget.DoDropObjects;
var
  LGroup: TACLTreeListGroup;
begin
  if Selection.Count = 0 then
    Exit;

  if DragAndDropController.DropTargetObject is TACLTreeListGroup then
    LGroup := TACLTreeListGroup(DragAndDropController.DropTargetObject)
  else if DragAndDropController.DropTargetObject is TACLTreeListNode then
    LGroup := TACLTreeListNode(DragAndDropController.DropTargetObject).Group
  else
    LGroup := nil;

  if LGroup <> nil then
  begin
    SubClass.Groups.Move(LGroup.Index +
      Ord(DragAndDropController.DropTargetObjectInsertMode = dtimAfter), Selection);
  end;
end;

procedure TACLTreeListGroupDragSortingDropTarget.PopulateSelection;
var
  I: Integer;
begin
  if HitTest.HitAtGroup then
  begin
    if not HitTest.Group.Selected then
      Selection.Add(HitTest.Group)
    else
      for I := 0 to SubClass.GroupCount - 1 do
      begin
        if SubClass.Group[I].Selected then
          Selection.Add(SubClass.Group[I]);
      end;
  end;
end;

{ TACLTreeListNodeDragSortingDropTarget }

constructor TACLTreeListNodeDragSortingDropTarget.Create(ASubClass: TACLTreeListSubClass);
begin
  inherited Create(ASubClass);
  FSelection := TACLTreeListNodeList.Create;
  PopulateSelection;
end;

destructor TACLTreeListNodeDragSortingDropTarget.Destroy;
begin
  FreeAndNil(FSelection);
  inherited Destroy;
end;

function TACLTreeListNodeDragSortingDropTarget.CalculateDropTarget(
  var AObject: TObject; var AMode: TACLTreeListDropTargetInsertMode): Boolean;
var
  LNode: TACLTreeListNode;
begin
  // Node
  if HitTest.HitAtNode then
  begin
    if not inherited then
      Exit(False);
  end
  else

  // Group
  if HitTest.HitAtGroup then
  begin
    AObject := HitTest.Group.Links.First;
    AMode := dtimBefore;
  end
  else
    Exit(False);

  LNode := AObject as TACLTreeListNode;
  if LNode.TopLevel.Group <> SelectedGroup then
    Exit(False);
  if Selection.Contains(LNode) or Selection.IsChild(LNode) then
    Exit(False);
  if CanChangeNodeLevel then
  begin
    if (AMode = dtimInto) and (LNode.ChildrenCount > 0) then
    begin
      if Selection.Contains(LNode.Children[LNode.ChildrenCount - 1]) then
        Exit(False);
    end;
  end
  else
  begin
    if LNode.Parent <> SelectedLevel then
      Exit(False);
    if AMode = dtimInto then
      Exit(False);
  end;
  case AMode of
    dtimBefore:
      Result := Selection.IndexOf(LNode.PrevSibling) < 0;
    dtimAfter:
      Result := Selection.IndexOf(LNode.NextSibling) < 0;
  else
    Result := True;
  end;
  Result := Result and SubClass.DoDragSortingOver(LNode, AMode);
end;

function TACLTreeListNodeDragSortingDropTarget.CanChangeNodeLevel: Boolean;
begin
  Result := SubClass.OptionsBehavior.DragSortingAllowChangeLevel;
end;

function TACLTreeListNodeDragSortingDropTarget.DoDragSortingDrop(
  ANode: TACLTreeListNode; AMode: TACLTreeListDropTargetInsertMode): Boolean;
begin
  Result := SubClass.DoDragSortingDrop(ANode, AMode);
end;

procedure TACLTreeListNodeDragSortingDropTarget.DoDropObjects;
var
  AInsertIndex: Integer;
  AList: TACLTreeListNodeList;
  AParentNode: TACLTreeListNode;
  I: Integer;
begin
  if DragAndDropController.DropTargetObject is TACLTreeListNode then
  begin
    AParentNode := TACLTreeListNode(DragAndDropController.DropTargetObject);

    if not DoDragSortingDrop(AParentNode, DragAndDropController.DropTargetObjectInsertMode) then
    begin
      AInsertIndex := AParentNode.ChildrenCount;
      case DragAndDropController.DropTargetObjectInsertMode of
        dtimBefore:
          begin
            AInsertIndex := AParentNode.Index;
            AParentNode := AParentNode.Parent;
          end;

        dtimAfter:
          begin
            AInsertIndex := AParentNode.Index + 1;
            AParentNode := AParentNode.Parent;
          end;
      else;
      end;

      for I := 0 to Selection.Count - 1 do
        Selection[I].Parent := AParentNode;

      AList := TACLTreeListNodeAccess(AParentNode).FSubNodes;
      for I := 0 to AList.Count - 1 do
      begin
        if AList[I].Selected then
          AList.List[I] := nil;
      end;
      for I := 0 to Selection.Count - 1 do
        AList.Insert(AInsertIndex + I, Selection[I]);
      AList.Pack;

      AParentNode.Expanded := True;
    end;
    SubClass.Changed([tlcnNodeIndex]);
  end;
end;

procedure TACLTreeListNodeDragSortingDropTarget.PopulateSelection;

  function ValidateSelection: Boolean;
  var
    ANode: TACLTreeListNode;
    I: Integer;
  begin
    Result := True;
    for I := 0 to Selection.Count - 1 do
    begin
      ANode := Selection[I];
      if ANode.TopLevel.Group <> SelectedGroup then
        Exit(False);
      if not CanChangeNodeLevel and (ANode.Parent <> SelectedLevel) then
        Exit(False);
    end;
  end;

begin
  if SubClass.SelectedCount > 0 then
  begin
    SelectedLevel := SubClass.Selected[0].Parent;
    SelectedGroup := SubClass.Selected[0].TopLevel.Group;
    Selection.Assign(SubClass.Selection);
    if not ValidateSelection then
    begin
      SelectedGroup := nil;
      SelectedLevel := nil;
      Selection.Clear;
    end;
  end;
end;

{ TACLTreeListCustomDragSortingObject }

procedure TACLTreeListCustomDragSortingObject.DragFinished(ACanceled: Boolean);
begin
  if FInternalDropTarget <> nil then
  try
    if not ACanceled and FDropAllowed then
    try
      FInternalDropTarget.DoDrop([], Mouse.CursorPos, daCopy);
    except
      {ignore}
    end;
  finally
    FInternalDropTarget.DoLeave;
    FInternalDropTarget := nil;
    UpdateDropTarget(nil);
  end;
  inherited;
end;

procedure TACLTreeListCustomDragSortingObject.DragMove(const P: TPoint; var ADeltaX, ADeltaY: Integer);
var
  LAction: TACLDropAction;
  LHint: string;
begin
  if FInternalDropTarget <> nil then
  begin
    LHint := '';
    LAction := daCopy;
    FInternalDropTarget.DoOver([], Mouse.CursorPos, LHint, FDropAllowed, LAction);
    if FDropAllowed then
      UpdateCursor(crDrag)
    else
      UpdateCursor(crNoDrop)
  end;
end;

function TACLTreeListCustomDragSortingObject.DragStart: Boolean;
begin
  FDropAllowed := True;
  if SubClass.OptionsBehavior.DropSource then
  begin
    StartDropSource([dsaCopy], Self, nil);
    Exit(True);
  end;
  if SubClass.OptionsBehavior.DragSorting then
  begin
    FInternalDropTarget := TACLTreeListNodeDragSortingDropTarget(GetDropTargetClass.Create(SubClass));
    FInternalDropTarget.DoEnter;
    UpdateDropTarget(FInternalDropTarget);
    Exit(True);
  end;
  Result := False;
end;

function TACLTreeListCustomDragSortingObject.GetDropTargetClass: TACLTreeListDropTargetClass;
begin
  Result := TACLTreeListNodeDragSortingDropTarget;
end;

procedure TACLTreeListCustomDragSortingObject.DropSourceBegin;
begin
  if SubClass.OptionsBehavior.DragSorting then
    UpdateDropTarget(GetDropTargetClass.Create(SubClass));
end;

procedure TACLTreeListCustomDragSortingObject.DropSourceEnd(
  AActions: TACLDropSourceActions; AShiftState: TShiftState);
begin
  UpdateDropTarget(nil);
end;

function TACLTreeListCustomDragSortingObject.GetSubClass: TACLTreeListSubClass;
begin
  Result := inherited SubClass as TACLTreeListSubClass;
end;

function TACLTreeListCustomDragSortingObject.GetHitTest: TACLTreeListHitTest;
begin
  Result := SubClass.HitTest;
end;

{ TACLTreeListColumnCustomDragObject }

constructor TACLTreeListColumnCustomDragObject.Create(AColumnViewInfo: TACLTreeListColumnViewInfo);
begin
  inherited Create;
  FColumnViewInfo := AColumnViewInfo;
  FColumn := ColumnViewInfo.Column;
  FSubClass := ColumnViewInfo.SubClass;
end;

function TACLTreeListColumnCustomDragObject.GetColumnBarViewInfo: TACLTreeListColumnBarViewInfo;
begin
  Result := SubClass.ViewInfo.Content.ColumnBarViewInfo;
end;

{ TACLTreeListColumnDragMoveObject }

procedure TACLTreeListColumnDragMoveObject.DoAutoScroll(ADirection: TAlign);
begin
  case ADirection of
    alLeft:
      SubClass.ScrollHorizontally(scLineUp);
    alRight:
      SubClass.ScrollHorizontally(scLineDown);
  end;
end;

procedure TACLTreeListColumnDragMoveObject.DragFinished(ACanceled: Boolean);
begin
  if not ACanceled then
  begin
    if SubClass.HitTest.HitAtColumn then
      ColumnViewInfo.Column.DrawIndex := SubClass.HitTest.Column.DrawIndex
    else if SubClass.OptionsCustomizing.ColumnVisibility then
      ColumnViewInfo.Column.Visible := False;
  end;
  UpdateHighlight(NullRect);
  inherited;
end;

procedure TACLTreeListColumnDragMoveObject.DragMove(const P: TPoint; var ADeltaX, ADeltaY: Integer);
begin
  UpdateAutoScrollDirection(P,
    TRect.Intersect(ColumnBarViewInfo.Bounds, SubClass.Bounds),
    ColumnBarViewInfo.Bounds.Size);
  UpdateHighlight;
  if SubClass.HitTest.HitAtColumn then
    UpdateCursor(crDefault)
  else if SubClass.OptionsCustomizing.ColumnVisibility then
    UpdateCursor(crDragRemove);
end;

function TACLTreeListColumnDragMoveObject.DragStart: Boolean;
begin
  Result := SubClass.OptionsCustomizing.ColumnOrder;
  if Result then
    InitializePreview(ColumnViewInfo);
end;

procedure TACLTreeListColumnDragMoveObject.Draw(ACanvas: TCanvas);
var
  LArrowDpi: Integer;
  LRect: TRect;
begin
  if not FHighlightBounds.IsEmpty then
  begin
    ACanvas.Brush.Color := ACanvas.Font.Color;
    ACanvas.FillRect(FHighlightBounds);

    LArrowDpi := MulDiv(SubClass.CurrentDpi, 3, 2);

    LRect := FHighlightBounds;
    LRect.Height := acGetArrowSize(makBottom, LArrowDpi).Height - 1;
    acDrawArrow(ACanvas, LRect, ACanvas.Brush.Color, makBottom, LArrowDpi);

    LRect := FHighlightBounds;
    LRect.Top := LRect.Bottom - acGetArrowSize(makTop, LArrowDpi).Height;
    acDrawArrow(ACanvas, LRect, ACanvas.Brush.Color, makTop, LArrowDpi);
  end;
end;

procedure TACLTreeListColumnDragMoveObject.UpdateHighlight;
var
  LColumnViewInfo: TACLTreeListColumnViewInfo;
  LRect: TRect;
begin
  if SubClass.HitTest.HitAtColumn then
  begin
    LColumnViewInfo := SubClass.HitTest.ColumnViewInfo;
    LRect := LColumnViewInfo.Bounds;
    if LColumnViewInfo.Column.DrawIndex <= ColumnViewInfo.Column.DrawIndex then
      LRect.Right := LRect.Left;
    LRect.Left := LRect.Right - 1;
    UpdateHighlight(LRect);
  end
  else
    UpdateHighlight(NullRect);
end;

procedure TACLTreeListColumnDragMoveObject.UpdateHighlight(const R: TRect);
begin
  if R <> FHighlightBounds then
  begin
    FHighlightBounds := R;
    SubClass.InvalidateRect(ColumnBarViewInfo.Bounds);
    SubClass.Update;
  end;
end;

{ TACLTreeListColumnDragResizeObject }

procedure TACLTreeListColumnDragResizeObject.DragMove(const P: TPoint; var ADeltaX, ADeltaY: Integer);
var
  LOldWidth: Integer;
begin
  SubClass.ViewInfo.Content.LockViewItemsPlacement;
  try
    if SubClass.OptionsView.Columns.AutoWidth then
      DragMoveAutoWidthColumns(P, ADeltaX, ADeltaY)
    else
    begin
      LOldWidth := dpiApply(Column.Width, CurrentDpi);
      Column.Width := dpiRevert(LOldWidth + ADeltaX, CurrentDpi);
      ADeltaX := dpiApply(Column.Width, CurrentDpi) - LOldWidth;
    end;
  finally
    SubClass.ViewInfo.Content.UnlockViewItemsPlacement;
  end;
end;

function TACLTreeListColumnDragResizeObject.DragStart: Boolean;
begin
  Result := Column.CanResize;
end;

procedure TACLTreeListColumnDragResizeObject.DragMoveAutoWidthColumns(
  const P: TPoint; var ADeltaX, ADeltaY: Integer);

  procedure DoResize(ACurr, ANext: TACLTreeListColumn; AModifier: Integer);
  var
    LOldWidth: Integer;
    LOldWidthScaled: Integer;
  begin
    LOldWidth := ANext.Width;
    LOldWidthScaled := dpiApply(LOldWidth, CurrentDpi);
    ANext.Width := dpiRevert(LOldWidthScaled - AModifier * ADeltaX, CurrentDpi);
    ADeltaX := AModifier * (LOldWidthScaled - dpiApply(ANext.Width, CurrentDpi));
    ACurr.Width := ACurr.Width - (ANext.Width - LOldWidth);
  end;

var
  LColumnViewInfo: TACLTreeListColumnViewInfo;
  LNextSibling: TACLTreeListColumn;
  I: Integer;
begin
  LNextSibling := Column.NextSibling;
  if LNextSibling = nil then Exit;

  SubClass.BeginUpdate;
  try
    for I := 0 to ColumnBarViewInfo.ChildCount - 1 do
    begin
      LColumnViewInfo := ColumnBarViewInfo.Children[I];
      LColumnViewInfo.Column.Width := dpiRevert(LColumnViewInfo.ActualWidth, CurrentDpi);
    end;
    if ADeltaX > 0 then
      DoResize(Column, LNextSibling, 1)
    else
      DoResize(LNextSibling, Column, -1);
  finally
    SubClass.EndUpdate;
  end;
end;

{ TACLTreeListGroupDragObject }

constructor TACLTreeListGroupDragObject.Create(AGroup: TACLTreeListGroup);
begin
  inherited Create;
  FGroup := AGroup;
end;

procedure TACLTreeListGroupDragObject.CheckSelection;
begin
  if not Group.Selected then
  begin
    SubClass.BeginUpdate;
    try
      SubClass.SelectNone;
      Group.Selected := True;
    finally
      SubClass.EndUpdate;
    end;
  end;
end;

function TACLTreeListGroupDragObject.GetDropTargetClass: TACLTreeListDropTargetClass;
begin
  Result := TACLTreeListGroupDragSortingDropTarget;
end;

procedure TACLTreeListGroupDragObject.StartDropSource(
  AActions: TACLDropSourceActions; ASource: IACLDropSourceOperation; ASourceObject: TObject);
begin
  CheckSelection;
  inherited StartDropSource(AActions, ASource, ASourceObject);
end;

{ TACLTreeListSelectionRectDragObject }

constructor TACLTreeListSelectionRectDragObject.Create(ANode: TACLTreeListNode);
begin
  inherited Create;
  FRange1 := ANode;
  FRange2 := ANode;
end;

function TACLTreeListSelectionRectDragObject.CanStartSelectionMode: Boolean;
begin
  Result := SubClass.OptionsSelection.MultiSelect;
end;

procedure TACLTreeListSelectionRectDragObject.CalculateRange(const ARect: TRect; out AStart, AFinish: TObject);
var
  LItem: TACLCompoundControlBaseContentCell;
  LNode: TACLTreeListNode;
begin
  AStart := nil;
  AFinish := nil;
  for LItem in Content.ViewItems do
  begin
    if LItem.Top + LItem.Height < ARect.Top then
      Continue;
    if LItem.Top > ARect.Bottom then
      Break;
    if not ARect.IntersectsWith(LItem.AbsBounds) then
      Continue;
    if Safe.Cast(LItem.Data, TACLTreeListNode, LNode) then
    begin
      if AStart = nil then
        AStart := LNode;
      AFinish := LNode;
    end
//    else
//      if Safe.Cast(LItem.Data, TACLTreeListGroup, LGroup) and not LGroup.Expanded then
//      begin
//        if AStart = nil then
//          AStart := LGroup;
//        AFinish := LGroup;
//      end;
  end;
end;

procedure TACLTreeListSelectionRectDragObject.DragFinished(ACanceled: Boolean);
begin
  inherited DragFinished(ACanceled);
  Content.SelectionRect := NullRect;
end;

procedure TACLTreeListSelectionRectDragObject.DragMove(
  const P: TPoint; var ADeltaX, ADeltaY: Integer);
var
  LItem1: TObject;
  LItem2: TObject;
  LPoint: TPoint;
begin
  if FSelectionMode then
  begin
    LPoint := P - Content.ViewItemsOrigin;
    UpdateAutoScrollDirection(
      HitTest.Point, Content.ViewItemsArea, Content.ContentSize);
    Content.SelectionRect := Rect(
      Min(FCapturePoint.X, LPoint.X),
      Min(FCapturePoint.Y, LPoint.Y),
      Max(FCapturePoint.X, LPoint.X),
      Max(FCapturePoint.Y, LPoint.Y));

    CalculateRange(Content.SelectionRect, LItem1, LItem2);
    if (LItem1 <> FRange1) or (LItem2 <> FRange2) then
    begin
      FRange1 := LItem1;
      FRange2 := LItem2;
      if (FRange1 <> nil) and (FRange2 <> nil) then
        SubClass.SelectRange(FRange1, FRange2, False, True, smSelect)
      else
        SubClass.SelectNone;
    end;
  end
  else
    inherited;
end;

function TACLTreeListSelectionRectDragObject.DragStart: Boolean;
begin
  if CanStartSelectionMode then
  begin
    FCapturePoint := HitTest.Point - Content.ViewItemsOrigin;
    FSelectionMode := True;
    Result := True;
  end
  else
    Result := SubClass.HasSelection and inherited;
end;

function TACLTreeListSelectionRectDragObject.GetContent: TACLTreeListContentViewInfo;
begin
  Result := SubClass.ViewInfo.Content;
end;

{ TACLTreeListNodeDragObject }

function TACLTreeListNodeDragObject.CanStartSelectionMode: Boolean;
var
  LColumn: TACLTreeListColumnViewInfo;
begin
  Result := False;
  if (SubClass.Columns.Count > 0) and inherited and HitTest.HitAtNode then
  begin
    if acIsShiftPressed([ssShift], HitTest.Shift) then
      Exit(True);
    LColumn := HitTest.ColumnViewInfo;
    Result := (LColumn = nil) or (HitTest.Point.X > LColumn.Bounds.Left + MulDiv(LColumn.Bounds.Width, 3, 4));
  end;
end;

{ TACLTreeListSubClass }

constructor TACLTreeListSubClass.Create(AOwner: IACLCompoundControlSubClassContainer);
begin
  inherited Create(AOwner);
  FColumns := CreateColumns;
  FEditingController := CreateEditingController;
  FOptionsBehavior := CreateOptionsBehavior;
  FOptionsCustomizing := CreateOptionsCustomizing;
  FOptionsSelection := CreateOptionsSelection;
  FOptionsView := CreateOptionsView;
  FGroups := CreateGroups;
  FIncSearch := TACLIncrementalSearch.Create;
  FIncSearch.OnChange := IncSearchChanged;
  FIncSearch.OnLookup := IncSearchFindCore;
  FSelection := TACLTreeListNodeList.Create;
  FStyleInplaceEdit := TACLStyleEdit.Create(Self);
  FStyleInplaceEditButton := TACLStyleEditButton.Create(Self);
  FStyleTreeList := CreateStyle;
  FStyleMenu := TACLStylePopupMenu.Create(Self);
end;

destructor TACLTreeListSubClass.Destroy;
begin
  FreeAndNil(FColumns); // first
  FreeAndNil(FGroups);
  FreeAndNil(FRootNode);
  FreeAndNil(FSorter);
  FreeAndNil(FStyleInplaceEdit);
  FreeAndNil(FStyleInplaceEditButton);
  FreeAndNil(FStyleMenu);
  FreeAndNil(FStyleTreeList);
  FreeAndNil(FOptionsView);
  FreeAndNil(FOptionsBehavior);
  FreeAndNil(FOptionsCustomizing);
  FreeAndNil(FOptionsSelection);
  FreeAndNil(FEditingController);
  FreeAndNil(FColumnsCustomizationMenu);
  FreeAndNil(FIncSearch);
  FreeAndNil(FSelection);
  inherited Destroy;
end;

procedure TACLTreeListSubClass.BeforeDestruction;
begin
  inherited BeforeDestruction;
  Safe.Call(EditingController.Cancel);
  Safe.Call(Clear);
end;

procedure TACLTreeListSubClass.DeleteSelected;
begin
  if HasSelection and DoCanDeleteSelected then
  begin
    BeginLongOperation;
    BeginUpdate;
    try
      DoDeleteSelected;
    finally
      EndUpdate;
      EndLongOperation;
    end;
  end;
end;

procedure TACLTreeListSubClass.ReloadData;
var
  AStoredPath: string;
begin
  BeginUpdate;
  try
    AStoredPath := GetPath(FocusedNode);
    try
      Clear;
      RootNode.HasChildren := True;
      RootNode.ChildrenNeeded;
    finally
      SetPath(AStoredPath);
    end;
  finally
    EndUpdate;
  end;
end;

function TACLTreeListSubClass.WantSpecialKey(Key: Word; Shift: TShiftState): Boolean;
begin
  Result := (Key = VK_ESCAPE) and (EditingController.IsEditing or IncSearch.Active);
end;

procedure TACLTreeListSubClass.SetTargetDPI(AValue: Integer);
begin
  FStyleInplaceEdit.TargetDPI := AValue;
  FStyleInplaceEditButton.TargetDPI := AValue;
  FStyleMenu.TargetDPI := AValue;
  FStyleTreeList.TargetDPI := AValue;
  inherited SetTargetDPI(AValue);
end;

procedure TACLTreeListSubClass.Localize(const ASection: string);
begin
  inherited Localize(ASection);
  Columns.Localize(ASection);
end;

procedure TACLTreeListSubClass.Clear;
begin
  BeginLongOperation;
  BeginUpdate;
  try
  {$REGION 'Improving Performance'}
    FocusedNode := nil;
    Groups.ClearLinks;
    if Selection.Count > 0 then
    begin
      Selection.Clear;
      Changed([tlcnSelection]);
    end;
  {$ENDREGION}
    AbsoluteVisibleNodes.Clear;
    RootNode.Clear;
  finally
    EndUpdate;
    EndLongOperation;
  end;
end;

procedure TACLTreeListSubClass.ConfigLoad(AConfig: TACLIniFile; const ASection, AItem: string);
begin
  Columns.ConfigLoad(AConfig, ASection, AItem + '.ColumnsData');
  if OptionsBehavior.SortingMode = tlsmDisabled then
    ResetSortingParams;
end;

procedure TACLTreeListSubClass.ConfigSave(AConfig: TACLIniFile; const ASection, AItem: string);
begin
  Columns.ConfigSave(AConfig, ASection, AItem + '.ColumnsData');
end;

procedure TACLTreeListSubClass.StartEditing(
  ANode: TACLTreeListNode; AColumn: TACLTreeListColumn = nil);
begin
  if OptionsBehavior.Editing then
    EditingController.Start(ANode, AColumn);
end;

procedure TACLTreeListSubClass.StopEditing;
begin
  EditingController.Cancel;
end;

procedure TACLTreeListSubClass.ExpandTo(AObject: TObject);
var
  LExpandable: IACLExpandableObject;
begin
  BeginUpdate;
  try
    repeat
      AObject := GetObjectParent(AObject);
      if Supports(AObject, IACLExpandableObject, LExpandable) then
        LExpandable.Expanded := True;
    until AObject = nil;
  finally
    EndUpdate;
  end;
end;

procedure TACLTreeListSubClass.MakeTop(AObject: TObject);
begin
  ScrollTo(AObject, TACLScrollToMode.MakeTop);
end;

procedure TACLTreeListSubClass.MakeVisible(AObject: TObject);
begin
  ScrollTo(AObject, TACLScrollToMode.MakeVisible);
end;

procedure TACLTreeListSubClass.MoveSelected(ADelta: Integer);
var
  LIndex: Integer;
  LIndexMax: Integer;
  LNode: TACLTreeListNode;
  LRoot: TACLTreeListNode;
begin
  if (FocusedNode <> nil) and (ADelta <> 0) then
  try
    BeginUpdate;
    try
      LRoot  := FocusedNode.Parent;
      LIndexMax := LRoot.ChildrenCount - 1;
      LIndex := IfThen(ADelta > 0, LIndexMax);
      while InRange(LIndex, 0, LIndexMax) do
      begin
        LNode := LRoot.Children[LIndex];
        if LNode.Selected then
        begin
          if InRange(LIndex + ADelta, 0, LIndexMax) then
            LNode.Index := LIndex + ADelta
          else
            Break;
        end;
        Dec(LIndex, Sign(ADelta));
      end;
    finally
      EndUpdate;
    end;
  finally
    DoDragSorting;
  end;
end;

procedure TACLTreeListSubClass.ScrollBy(ADeltaX, ADeltaY: Integer);
begin
  Viewport := Viewport + Point(ADeltaX, ADeltaY);
end;

procedure TACLTreeListSubClass.ScrollByLines(
  ALines: Integer; ADirection: TACLMouseWheelDirection);
begin
  ContentViewInfo.ScrollByLines(ALines, ADirection);
end;

procedure TACLTreeListSubClass.ScrollTo(AObject: TObject;
  AMode: TACLScrollToMode; AColumn: TACLTreeListColumn = nil);
var
  ADelta: TPoint;
begin
  ExpandTo(AObject);
  if ContentViewInfo.CalculateScrollDelta(AObject, AMode, ADelta, AColumn) then
    ScrollBy(ADelta.X, ADelta.Y);
end;

procedure TACLTreeListSubClass.ScrollHorizontally(const AScrollCode: TScrollCode);
begin
  ContentViewInfo.ScrollHorizontally(AScrollCode);
end;

procedure TACLTreeListSubClass.ScrollVertically(const AScrollCode: TScrollCode);
begin
  ContentViewInfo.ScrollVertically(AScrollCode);
end;

procedure TACLTreeListSubClass.GroupBy(
  AColumn: TACLTreeListColumn; AResetPrevSortingParams: Boolean = False);
begin
  if AColumn <> nil then
  begin
    BeginUpdate;
    try
      if AResetPrevSortingParams then
        ResetGrouppingParams;
      GetGroupByList.Add(AColumn);
      Changed([tlcnGrouping, tlcnMakeVisible]);
    finally
      EndUpdate;
    end;
  end;
end;

procedure TACLTreeListSubClass.Regroup;
begin
  ProcessChanges([tlcnGrouping, tlcnMakeVisible]);
end;

procedure TACLTreeListSubClass.ResetGrouppingParams;
begin
  if GetGroupByList.Count > 0 then
  begin
    GetGroupByList.Clear;
    Changed([tlcnGrouping, tlcnMakeVisible]);
  end;
end;

procedure TACLTreeListSubClass.ResetSortingParams;
begin
  GetSortByList.Clear;
end;

procedure TACLTreeListSubClass.Resort;
begin
  BeginLongOperation;
  try
    ProcessChanges([tlcnSorting, tlcnMakeVisible] + [tlcnGrouping] * FChanges);
  finally
    EndLongOperation;
  end;
end;

procedure TACLTreeListSubClass.SortBy(AColumn: TACLTreeListColumn; AResetPrevSortingParams: Boolean);
const
  RotationMap: array[TACLSortDirection] of TACLSortDirection = (sdAscending, sdDescending, sdDefault);
var
  ADirection: TACLSortDirection;
begin
  if AColumn.SortByIndex < 0 then
    ADirection := sdAscending
  else
    ADirection := RotationMap[AColumn.SortDirection];

  SortBy(AColumn, ADirection, AResetPrevSortingParams);
end;

procedure TACLTreeListSubClass.Sort(ACustomSortProc: TACLTreeListNodeCompareEvent);
begin
  ResetSortingParams;
  OnCompare := ACustomSortProc;
  Resort;
  OnCompare := nil;
end;

procedure TACLTreeListSubClass.SortBy(AColumn: TACLTreeListColumn;
  ADirection: TACLSortDirection; AResetPrevSortingParams: Boolean);
var
  ASortByList: TACLTreeListColumnList;
begin
  if (AColumn <> nil) and (AColumn.Columns <> Columns) then
    raise EInvalidArgument.Create('Column that you specified not owned by this TreeList.');
  if AColumn <> nil then
  begin
    BeginUpdate;
    try
      ASortByList := GetSortByList;
      if AResetPrevSortingParams or (OptionsBehavior.SortingMode <> tlsmMulti) then
        ResetSortingParams;

      if ADirection = sdDefault then
      begin
        ASortByList.Remove(AColumn);
        if ASortByList.Count = 0 then
          DoSortReset;
      end
      else
        if AColumn.SortByIndex < 0 then
          ASortByList.Add(AColumn);

      TACLTreeListColumnAccess(AColumn).FSortDirection := ADirection;
      Resort;
    finally
      EndUpdate;
    end;
  end;
end;

function TACLTreeListSubClass.FindByPath(APath: string;
  AIgnoreCase: Boolean = True; AExactMatch: Boolean = False): TACLTreeListNode;

  function TryFindSubPath(var ANode: TACLTreeListNode; var APath: string): Boolean;
  var
    ACaption: string;
    ACaptionLength: Integer;
    AChildNode: TACLTreeListNode;
    APathLength: Integer;
    I: Integer;
  begin
    ANode.ChildrenNeeded;
    APathLength := Length(APath);
    for I := 0 to ANode.ChildrenCount - 1 do
    begin
      AChildNode := ANode.Children[I];
      ACaption := GetCaptionForPath(AChildNode);
      ACaptionLength := Length(ACaption);
      if (APathLength > ACaptionLength) and CharInSet(APath[ACaptionLength + 1], ['\', '/']) and
        (acCompareStrings(PChar(APath), PChar(ACaption), ACaptionLength, ACaptionLength, AIgnoreCase) = 0) then
      begin
        ANode := AChildNode;
        APath := Copy(APath, ACaptionLength + 2, MaxInt);
        Exit(True);
      end;
    end;
    Result := False;
  end;

var
  ALast: TACLTreeListNode;
begin
  ALast := RootNode;
  APath := acIncludeTrailingPathDelimiter(APath);
  while APath <> '' do
  begin
    if not TryFindSubPath(ALast, APath) then
      Break;
  end;
  if AExactMatch and (APath <> '') then
    Result := nil
  else if ALast <> RootNode then
    Result := ALast
  else
    Result := nil;
end;

function TACLTreeListSubClass.GetPath(ANode: TACLTreeListNode): string;
begin
  if (ANode <> RootNode) and (ANode <> nil) then
    Result := GetPath(ANode.Parent) + GetCaptionForPath(ANode) + PathDelim
  else
    Result := '';
end;

procedure TACLTreeListSubClass.SetPath(const APath: string);
begin
  FocusedNode := FindByPath(APath);
end;

procedure TACLTreeListSubClass.SelectAll;
var
  AObjectToFocus: TObject;
begin
  if AbsoluteVisibleNodes.Count > 0 then
  begin
    AObjectToFocus := FocusedObject;
    if AObjectToFocus = nil then
      AObjectToFocus := AbsoluteVisibleNodes.First;
    SelectRange(AbsoluteVisibleNodes.First,
      AbsoluteVisibleNodes.Last, AObjectToFocus, True, False, smSelect);
  end;
end;

procedure TACLTreeListSubClass.SelectInvert;
begin
  if (AbsoluteVisibleNodes.Count > 0) and OptionsSelection.MultiSelect then
  begin
    BeginUpdate;
    try
      SelectRange(AbsoluteVisibleNodes.First, AbsoluteVisibleNodes.Last, nil, False, False, smInvert);
      if Selection.Count > 0 then
        SetFocusedObject(Selection.First, False);
    finally
      EndUpdate;
    end;
  end;
end;

procedure TACLTreeListSubClass.SelectNone;
begin
  BeginUpdate;
  try
    while Selection.Count > 0 do
      Selection.Last.Selected := False;
    FocusedNode := nil;
  finally
    EndUpdate;
  end;
end;

procedure TACLTreeListSubClass.SelectObject(AObject: TObject; AMode: TACLSelectionMode; AIsMedium: Boolean);
var
  LSelectable: IACLSelectableObject;
begin
  if (AObject is TACLTreeListGroup) and AIsMedium then
    Exit;
  if Supports(AObject, IACLSelectableObject, LSelectable) then
    case AMode of
      smSelect:
        LSelectable.Selected := True;
      smUnselect:
        LSelectable.Selected := False;
      smInvert:
        LSelectable.Selected := not LSelectable.Selected;
    end;
end;

procedure TACLTreeListSubClass.SelectOnMouseDown(AButton: TMouseButton; AShift: TShiftState);

  procedure SetFocusCore(ASelected: Boolean; ADropSelection: Boolean = True; AMakeVisible: Boolean = True);
  var
    LObjectToFocus: TObject;
  begin
    BeginUpdate;
    try
      if HitTest.HitAtGroup then
      begin
        if OptionsBehavior.GroupsFocusOnClick or not HitTest.Group.Expanded then
          LObjectToFocus := HitTest.Group
        else
          LObjectToFocus := HitTest.Group.Links.First;
      end
      else
        LObjectToFocus := HitTest.HitObject;

      SetFocusedObject(LObjectToFocus, ADropSelection, AMakeVisible);
      SelectObject(HitTest.HitObject, TACLSelectionMode(Ord(ASelected)), False);
    finally
      EndUpdate;
    end;
  end;

begin
  FWasSelected := IsSelected(HitTest.HitObject);
  case AButton of
    mbRight, mbMiddle:
      if not FWasSelected then
        SetFocusCore(True);

    mbLeft:
      if OptionsSelection.MultiSelect and (IsMultiSelectOperation(AShift) or FWasSelected) then
      begin
        if ssShift in AShift then
          SelectRange(FStartObject, HitTest.HitObject, AShift)
        else if ssCtrl in AShift then
          SetFocusCore(not FWasSelected, False, False)
        else
          SetFocusCore(True, False, False);
      end
      else
        SetFocusCore(True);
  else;
  end;
end;

procedure TACLTreeListSubClass.SelectRange(AFirstObject, ALastObject: TObject; AShift: TShiftState);
begin
  SelectRange(AFirstObject, ALastObject, True, [ssCtrl] * AShift = [],
    TACLSelectionMode(([ssCtrl] * AShift = []) or IsSelected(AFirstObject)));
end;

procedure TACLTreeListSubClass.SelectRange(AFirstObject, ALastObject: TObject;
  AMakeVisible, ADropSelection: Boolean; AMode: TACLSelectionMode);
begin
  SelectRange(AFirstObject, ALastObject, ALastObject, AMakeVisible, ADropSelection, AMode);
end;

procedure TACLTreeListSubClass.SelectRange(
  AFirstObject, ALastObject, AObjectToFocus: TObject;
  AMakeVisible, ADropSelection: Boolean; AMode: TACLSelectionMode);
var
  LCell1: TACLCompoundControlBaseContentCell;
  LCell2: TACLCompoundControlBaseContentCell;
  LIndex1, LIndex2: Integer;
  I: Integer;
begin
  if ContentViewInfo.ViewItems.Find(AFirstObject, LCell1) and
     ContentViewInfo.ViewItems.Find(ALastObject, LCell2) then
  begin
    LIndex1 := ContentViewInfo.ViewItems.IndexOf(LCell1);
    LIndex2 := ContentViewInfo.ViewItems.IndexOf(LCell2);

    BeginUpdate;
    try
      if ADropSelection then
        SelectNone;
      for I := Min(LIndex1, LIndex2) to Max(LIndex1, LIndex2) do
        SelectObject(ContentViewInfo.ViewItems[I].Data, AMode, (I <> LIndex1) and (I <> LIndex2));
      SetFocusedObject(AObjectToFocus, False, AMakeVisible);
    finally
      EndUpdate;
    end;
  end;
end;

procedure TACLTreeListSubClass.StyleGetColors(AEven: Boolean;
  out ABackgroundColor: TAlphaColor;
  out AForegroundColor: TColor; ANode: TACLTreeListNode = nil);
begin
  if AEven then
    ABackgroundColor := Style.RowColor2.Value
  else
    ABackgroundColor := Style.RowColor1.Value;

  if EnabledContent and Container.GetEnabled then
    AForegroundColor := Style.RowColorText.AsColor
  else
    AForegroundColor := Style.RowColorDisabledText.AsColor;

  if ANode = nil then
    Exit;
  if ANode.Selected then
  begin
    if not Focused then
    begin
      ABackgroundColor := acGetActualColor(Style.RowColorSelected.Value, ABackgroundColor);
      ABackgroundColor := acGetActualColor(Style.RowColorSelectedInactive.Value, ABackgroundColor);
      AForegroundColor := acGetActualColor(Style.RowColorSelectedText.AsColor, AForegroundColor);
      AForegroundColor := acGetActualColor(Style.RowColorSelectedTextInactive.AsColor, AForegroundColor);
    end
    else // Control is focused
    begin
      ABackgroundColor := acGetActualColor(Style.RowColorSelected.Value, ABackgroundColor);
      AForegroundColor := acGetActualColor(Style.RowColorSelectedText.AsColor, AForegroundColor);
      if ANode = FocusedObject then
      begin
        if not OptionsSelection.FocusCell or (FocusedColumn = nil) then
          ABackgroundColor := acGetActualColor(Style.RowColorFocused.Value, ABackgroundColor);
        AForegroundColor := acGetActualColor(Style.RowColorFocusedText.AsColor, AForegroundColor);
      end;
    end;
  end;

  if (ANode = HoveredObject) and OptionsBehavior.HotTrack then
  begin
    if Style.RowColorHovered.Value.IsValid then
      ABackgroundColor := Style.RowColorHovered.Value;
    if Style.RowColorHoveredText.Value.IsValid then
      AForegroundColor := Style.RowColorHoveredText.AsColor;
  end;

  if Assigned(OnGetNodeBackground) then
    OnGetNodeBackground(Self, ANode, ABackgroundColor);
end;

procedure TACLTreeListSubClass.StylePrepareFont(
  ACanvas: TCanvas; AFontIndex: Integer; ASuperscript: Boolean);
begin
  ACanvas.Refresh;
  ACanvas.Brush.Style := bsSolid;

  if AFontIndex < 0 then
    ACanvas.SetScaledFont(Font)
  else
    ACanvas.Font.Assign(Style.GetFont(AFontIndex));

  if ASuperscript then
    ACanvas.Font.Height := MulDiv(ACanvas.Font.Height, 2, 3);

  ACanvas.Brush.Style := bsClear;
end;

function TACLTreeListSubClass.CreateDragAndDropController: TACLCompoundControlDragAndDropController;
begin
  Result := TACLTreeListDragAndDropController.Create(Self);
end;

function TACLTreeListSubClass.CreateHitTest: TACLHitTestInfo;
begin
  Result := TACLTreeListHitTest.Create;
end;

function TACLTreeListSubClass.CreateColumns: TACLTreeListColumns;
begin
  Result := TACLTreeListColumns.Create(Self);
end;

function TACLTreeListSubClass.CreateEditingController: TACLTreeListEditingController;
begin
  Result := TACLTreeListEditingController.Create(Self);
end;

function TACLTreeListSubClass.CreateGroups: TACLTreeListGroups;
begin
  Result := TACLTreeListGroups.Create(Self);
end;

function TACLTreeListSubClass.CreateInplaceEdit(
  const AParams: TACLInplaceInfo; out AEdit: TComponent): Boolean;
begin
  AEdit := DoEditCreate(AParams);
  if AEdit <> nil then
    DoEditInitialize(AParams, AEdit);
  Result := Assigned(AEdit);
end;

function TACLTreeListSubClass.CreateNode: TACLTreeListNode;
begin
  if FNodeClass = nil then
  begin
    FNodeClass := TACLTreeListStringNode;
    DoGetNodeClass(FNodeClass);
  end;
  Result := FNodeClass.Create(Self);
end;

function TACLTreeListSubClass.CreateOptionsBehavior: TACLTreeListOptionsBehavior;
begin
  Result := TACLTreeListOptionsBehavior.Create(Self);
end;

function TACLTreeListSubClass.CreateOptionsCustomizing: TACLTreeListOptionsCustomizing;
begin
  Result := TACLTreeListOptionsCustomizing.Create(Self);
end;

function TACLTreeListSubClass.CreateOptionsSelection: TACLTreeListOptionsSelection;
begin
  Result := TACLTreeListOptionsSelection.Create(Self);
end;

function TACLTreeListSubClass.CreateOptionsView: TACLTreeListOptionsView;
begin
  Result := TACLTreeListOptionsView.Create(Self);
end;

function TACLTreeListSubClass.CreateSorter: TACLTreeListSorter;
begin
  Result := TACLTreeListSorter.Create(Self);
end;

function TACLTreeListSubClass.CreateStyle: TACLStyleTreeList;
begin
  Result := TACLStyleTreeList.Create(Self);
end;

function TACLTreeListSubClass.CreateViewInfo: TACLCompoundControlCustomViewInfo;
begin
  Result := TACLTreeListViewInfo.Create(Self);
end;

function TACLTreeListSubClass.GetCaptionForPath(ANode: TACLTreeListNode): string;
begin
  Result := ANode.Caption;
end;

function TACLTreeListSubClass.DoCanDeleteSelected: Boolean;
begin
  Result := True;
  if Assigned(OnCanDeleteSelected) then
    OnCanDeleteSelected(Self, Result);
end;

function TACLTreeListSubClass.DoColumnClick(AColumn: TACLTreeListColumn): Boolean;
begin
  Result := False;
  if Assigned(OnColumnClick) then
    OnColumnClick(Self, AColumn.Index, Result);
end;

procedure TACLTreeListSubClass.DoDeleteSelected;
var
  AList: TACLTreeListNodeList;
  ANode: TACLTreeListNode;
  I: Integer;
begin
  AList := TACLTreeListNodeList.Create;
  try
    AList.Capacity := Selection.Count;
    for I := 0 to Selection.Count - 1 do
    begin
      ANode := Selection[I];
      if ANode.IsTopLevel or not ANode.Parent.Selected then
        AList.Add(ANode)
    end;
    Selection.Clear;
    for I := AList.Count - 1 downto 0 do
      AList[I].Free;
    Changed([tlcnSelection]);
  finally
    AList.Free;
  end;
end;

procedure TACLTreeListSubClass.DoDragSorting;
begin
  CallNotifyEvent(Self, OnDragSorting);
end;

function TACLTreeListSubClass.DoDragSortingDrop(
  ANode: TACLTreeListNode; AMode: TACLTreeListDropTargetInsertMode): Boolean;
begin
  Result := False;
  if Assigned(OnDragSortingNodeDrop) then
    OnDragSortingNodeDrop(Self, ANode, AMode, Result);
end;

function TACLTreeListSubClass.DoDragSortingOver(
  ANode: TACLTreeListNode; AMode: TACLTreeListDropTargetInsertMode): Boolean;
begin
  Result := True;
  if Assigned(OnDragSortingNodeOver) then
    OnDragSortingNodeOver(Self, ANode, AMode, Result);
end;

procedure TACLTreeListSubClass.DoDrop(Data: TACLDropTarget; Action: TACLDropAction;
  Target: TACLTreeListNode; Mode: TACLTreeListDropTargetInsertMode);
begin
  if Assigned(OnDrop) then
    OnDrop(Self, Data, Action, Target, Mode);
end;

procedure TACLTreeListSubClass.DoDropOver(Data: TACLDropTarget;
  var Action: TACLDropAction; var Target: TObject;
  var Mode: TACLTreeListDropTargetInsertMode; var Allow: Boolean);
begin
  if Assigned(OnDropOver) then
    OnDropOver(Self, Data, Action, Target, Mode, Allow);
end;

procedure TACLTreeListSubClass.DoFocusedColumnChanged;
begin
  CallNotifyEvent(Self, OnFocusedColumnChanged);
end;

procedure TACLTreeListSubClass.DoFocusedNodeChanged;
begin
  CallNotifyEvent(Self, OnFocusedNodeChanged);
end;

procedure TACLTreeListSubClass.DoGetNodeClass(var ANodeClass: TACLTreeListNodeClass);
begin
  if Assigned(OnGetNodeClass) then
    OnGetNodeClass(Self, ANodeClass);
end;

procedure TACLTreeListSubClass.DoGetNodeHeight(ANode: TACLTreeListNode; var AHeight: Integer);
begin
  if Assigned(OnGetNodeHeight) then
    OnGetNodeHeight(Self, ANode, AHeight);
end;

procedure TACLTreeListSubClass.DoGetNodeCellDisplayText(
  ANode: TACLTreeListNode; AValueIndex: Integer; var AText: string);
begin
  if Assigned(OnGetNodeCellDisplayText) then
    OnGetNodeCellDisplayText(Self, ANode, AValueIndex, AText);
end;

procedure TACLTreeListSubClass.DoGetNodeCellStyle(
  AFont: TFont; ANode: TACLTreeListNode; AColumn: TACLTreeListColumn;
  out ATextAlignment: TAlignment);
var
  AFontStyles: TFontStyles;
begin
  if AColumn <> nil then
    ATextAlignment := AColumn.TextAlign
  else
    ATextAlignment := taLeftJustify;

  if Assigned(OnGetNodeCellStyle) then
  begin
    AFontStyles := AFont.Style;
    OnGetNodeCellStyle(Self, ANode, AColumn, AFontStyles, ATextAlignment);
    AFont.Style := AFontStyles;
  end;
end;

procedure TACLTreeListSubClass.DoGetNodeChildren(ANode: TACLTreeListNode);
begin
  if Assigned(OnGetNodeChildren) then
    OnGetNodeChildren(Self, ANode);
end;

procedure TACLTreeListSubClass.DoNodeChecked(ANode: TACLTreeListNode);
begin
  if Assigned(OnNodeChecked) then
    OnNodeChecked(Self, ANode);
end;

function TACLTreeListSubClass.DoNodeDblClicked(ANode: TACLTreeListNode): Boolean;
begin
  Result := Assigned(OnNodeDblClicked);
  if Result then
    OnNodeDblClicked(Self, ANode);
end;

procedure TACLTreeListSubClass.DoSelectionChanged;
begin
  CallNotifyEvent(Self, OnSelectionChanged);
end;

procedure TACLTreeListSubClass.DoSorting;
begin
  CallNotifyEvent(Self, OnSorting);
end;

procedure TACLTreeListSubClass.DoSorted;
begin
  CallNotifyEvent(Self, OnSorted);
end;

procedure TACLTreeListSubClass.DoSortReset;
begin
  CallNotifyEvent(Self, OnSortReset);
end;

function TACLTreeListSubClass.DoCustomDrawColumnBar(ACanvas: TCanvas; const R: TRect): Boolean;
begin
  Result := False;
  if Assigned(OnCustomDrawColumnBar) then
    OnCustomDrawColumnBar(Self, ACanvas, R, Result);
end;

function TACLTreeListSubClass.DoCustomDrawNode(
  ACanvas: TCanvas; const R: TRect; ANode: TACLTreeListNode): Boolean;
begin
  Result := False;
  if Assigned(OnCustomDrawNode) then
    OnCustomDrawNode(Self, ACanvas, R, ANode, Result);
end;

function TACLTreeListSubClass.DoCustomDrawNodeCell(
  ACanvas: TCanvas; var AData: TACLTreeListNodeCustomDrawData): Boolean;
begin
  Result := False;
  if Assigned(OnCustomDrawNodeCell) then
    OnCustomDrawNodeCell(Self, ACanvas, AData, Result);
end;

function TACLTreeListSubClass.DoCustomDrawNodeCellValue(
  ACanvas: TCanvas; var AData: TACLTreeListNodeCustomDrawData): Boolean;
begin
  Result := False;
  if Assigned(OnCustomDrawNodeCellValue) then
    OnCustomDrawNodeCellValue(Self, ACanvas, AData, Result);
end;

procedure TACLTreeListSubClass.DoEditKeyDown(var AKey: Word; AShiftState: TShiftState);
begin
  if Assigned(OnEditKeyDown) then
    OnEditKeyDown(Self, AKey, AShiftState);
end;

procedure TACLTreeListSubClass.DoEdited(ARow, AColumn: Integer);
begin
  if Assigned(OnEdited) then
    OnEdited(Self, AColumn, ARow);
end;

procedure TACLTreeListSubClass.DoEditing(ARow, AColumn: Integer; var AValue: string);
begin
  if Assigned(OnEditing) then
    OnEditing(Self, AColumn, ARow, AValue);
end;

function TACLTreeListSubClass.DoEditCreate(const AParams: TACLInplaceInfo): TComponent;
var
  AHandled: Boolean;
begin
  AHandled := False;
  if Assigned(OnEditCreate) then
    Result := OnEditCreate(Self, AParams, AHandled)
  else
    Result := nil;

  if not AHandled and (Result = nil) then
    Result := TACLEdit.CreateInplace(AParams);
end;

procedure TACLTreeListSubClass.DoEditInitialize(const AParams: TACLInplaceInfo; AEdit: TComponent);
begin
  if Assigned(OnEditInitialize) then
    OnEditInitialize(Self, AParams, AEdit);
end;

function TACLTreeListSubClass.CheckFocusedObject: BOolean;
begin
  Result := FocusedObject <> nil;
  if not Result and (ContentViewInfo.ViewItems.Count > 0) then
    SetFocusedObject(ContentViewInfo.ViewItems.First.Data);
end;

procedure TACLTreeListSubClass.FocusChanged;
begin
  inherited;
  if not Focused then
    EditingController.Apply;
end;

procedure TACLTreeListSubClass.SetFocusedObject(
  AObject: TObject; ADropSelection: Boolean; AMakeVisible: Boolean = True);
var
  LPrevFocusedColumn: TObject;
  LPrevFocusedObject: TObject;
begin
  if AObject = RootNode then
    Exit;
  if not EnabledContent then
    AObject := nil;
  if not FFocusing then
  begin
    FFocusing := True;
    BeginUpdate;
    try
      LPrevFocusedObject := FFocusedObject;
      LPrevFocusedColumn := FFocusedColumn;

      if IncSearch.Mode <> ismFilter then
        IncSearch.Cancel;
      if ADropSelection then
      begin
        if (Selection.Count > 1) or (AObject <> FFocusedObject) then // Гасим лишние нотификации
          SelectNone;
      end;
      ExpandTo(AObject);
      SelectObject(AObject, smSelect, False);
      FFocusedColumn := nil;
      FFocusedObject := AObject; // после SelectObject

      Changed([cccnContent]);
      if LPrevFocusedObject <> FFocusedObject then
        Changed([tlcnFocusedNode]);
      if LPrevFocusedColumn <> FFocusedColumn then
        Changed([tlcnFocusedColumn]);
      if AMakeVisible and (FFocusedObject <> nil) then
        Changed([tlcnMakeVisible]);
    finally
      EndUpdate;
      FFocusing := False;
    end;
  end;
end;

procedure TACLTreeListSubClass.ValidateFocusedObject;
var
  LFocusedObject: TObject;
begin
  LFocusedObject := GetNearestVisible(FocusedObject);
  if LFocusedObject <> FocusedObject then
    SetFocusedObject(LFocusedObject, False, False);
  if not (Columns.IsValid(FocusedColumn) and FocusedColumn.Visible) then
    FocusedColumn := nil;
end;

procedure TACLTreeListSubClass.ColumnSetVisibilityHandler(Sender: TObject);
var
  LIndex: Integer;
begin
  LIndex := (Sender as TComponent).Tag;
  if Columns.IsValid(LIndex) then
    Columns[LIndex].Visible := (Sender as TMenuItem).Checked;
end;

procedure TACLTreeListSubClass.ColumnCustomizationMenuShow(const P: TPoint);
begin
  GetColumnCustomizationMenu.Popup(ClientToScreen(P));
end;

function TACLTreeListSubClass.GetColumnCustomizationMenu: TACLPopupMenu;
var
  AColumn: TACLTreeListColumn;
  AMenuItem: TMenuItem;
  I: Integer;
begin
  if FColumnsCustomizationMenu = nil then
    FColumnsCustomizationMenu := TACLPopupMenu.Create(Self);
  Result := FColumnsCustomizationMenu;
  Result.Options.CloseMenuOnItemCheck := False;
  Result.Style.Assign(StyleMenu);
  Result.Style.Collection := StyleMenu.Collection;
  Result.Items.Clear;
  for I := 0 to Columns.Count - 1 do
  begin
    AColumn := Columns.ItemsByDrawingIndex[I];
    AMenuItem := Result.Items.AddItem(AColumn.Caption, AColumn.Index, ColumnSetVisibilityHandler);
    AMenuItem.Checked := AColumn.Visible;
    AMenuItem.AutoCheck := True;
  end;
end;

procedure TACLTreeListSubClass.ProcessChanges(AChanges: TIntegerSet);
begin
  if AChanges - [cccnContent] <> [] then
    EditingController.ProcessChanges(AChanges);

  if (cccnContent in AChanges) and not EnabledContent then
  begin
    if SelectedCount > 0 then
      SelectNone;
  end;

  if cccnStruct in AChanges then
    Groups.Validate;

  if [tlcnNodeIndex, tlcnGroupIndex] * AChanges <> [] then
  begin
    Sorter.SortBy.Clear;
    Include(AChanges, cccnStruct);
    if tlcnGroupIndex in AChanges then
      Sorter.ReorderNodesByGroupsPosition
    else
      Include(AChanges, tlcnGrouping);
  end;

  if [tlcnSorting, tlcnGrouping] * AChanges <> [] then
  begin
    Sorter.Sort(tlcnGrouping in AChanges);
    Include(AChanges, cccnStruct);
  end;

  if tlcnSettingsFocus in AChanges then
    SetFocusedObject(nil);

  if tlcnSettingsIncSearch in AChanges then
  begin
    IncSearch.Cancel;
    IncSearch.Mode := OptionsBehavior.IncSearchMode;
  end;

  inherited ProcessChanges(AChanges);

  if cccnStruct in AChanges then
    ValidateFocusedObject;

  if tlcnMakeVisible in AChanges then
    ScrollTo(FocusedObject, TACLScrollToMode.MakeVisible, FocusedColumn);

  if [cccnStruct, cccnLayout, tlcnData] * AChanges <> [] then
  begin
    if OptionsBehavior.AutoBestFit then
      Columns.ApplyBestFit(True);
  end;

  if tlcnSelection in AChanges then
    DoSelectionChanged;
  if tlcnFocusedNode in AChanges then
    DoFocusedNodeChanged;
  if tlcnFocusedColumn in AChanges then
    DoFocusedColumnChanged;
  if tlcnSettingsSorting in AChanges then
  begin
    Sorter.SortBy.Clear;
    Resort;
  end;
end;

function TACLTreeListSubClass.CheckIncSearchColumn: Boolean;
var
  AIndex: Integer;
begin
  AIndex := OptionsBehavior.IncSearchColumnIndex;
  if InRange(AIndex, 0, ContentViewInfo.ColumnBarViewInfo.ChildCount - 1) then
    FIncSearchColumnIndex := ContentViewInfo.ColumnBarViewInfo.Children[AIndex].AbsoluteIndex
  else
    FIncSearchColumnIndex := IfThen(AIndex < 0, -1);

  Result := IncSearchColumnIndex >= 0;
end;

function TACLTreeListSubClass.GetHighlightBounds(const AText: string;
  AAbsoluteColumnIndex: Integer; out AHighlightStart, AHighlightFinish: Integer): Boolean;
begin
  Result := (AAbsoluteColumnIndex = IncSearchColumnIndex) and
    IncSearch.GetHighlightBounds(AText, AHighlightStart, AHighlightFinish);
end;

procedure TACLTreeListSubClass.IncSearchChanged(Sender: TObject);
begin
  if OptionsBehavior.IncSearchMode = ismFilter then
  begin
    Changed([cccnStruct]);
    if not IsUpdateLocked and OptionsBehavior.IncSearchAutoSelect then
    begin
      if AbsoluteVisibleNodes.Count > 0 then
        FocusedNode := AbsoluteVisibleNodes.First
      else
        FocusedNode := nil;
    end;
  end;
  if Assigned(OnIncSearch) then
    OnIncSearch(Self);
  Changed([cccnContent]);
end;

function TACLTreeListSubClass.IncSearchContains(ANode: TACLTreeListNode): Boolean;
var
  I: Integer;
begin
  Result := IncSearch.Contains(ANode.Values[IncSearchColumnIndex]);

  if not Result and ANode.HasChildren then
  begin
    for I := 0 to ANode.ChildrenCount - 1 do
      if IncSearchContains(ANode.Children[I]) then
        Exit(True);
  end;
end;

procedure TACLTreeListSubClass.ProcessGesture(
  const AEventInfo: TGestureEventInfo; var AHandled: Boolean);
begin
{$IFNDEF FPC}
  if AEventInfo.GestureID = igiPan then
  begin
    if gfBegin in AEventInfo.Flags then
      FTapLocation := AEventInfo.Location;
    ScrollBy(FTapLocation.X - AEventInfo.Location.X, FTapLocation.Y - AEventInfo.Location.Y);
    FTapLocation := AEventInfo.Location;
    AHandled := True;
  end;
{$ENDIF}
end;

procedure TACLTreeListSubClass.IncSearchFindCore(Sender: TObject; var AFound: Boolean);

  function FindNode(AStartIndex, AFinishIndex: Integer): TACLTreeListNode; overload;
  var
    I: Integer;
  begin
    for I := AStartIndex to AFinishIndex do
    begin
      if IncSearch.Contains(AbsoluteVisibleNodes[I].Values[IncSearchColumnIndex]) then
        Exit(AbsoluteVisibleNodes[I]);
    end;
    Result := nil;
  end;

  function FindNode(out ANode: TACLTreeListNode): Boolean; overload;
  var
    AIndex: Integer;
  begin
    AIndex := Max(0, AbsoluteVisibleNodes.IndexOf(FocusedObject));
    ANode := FindNode(AIndex, AbsoluteVisibleNodes.Count - 1);
    if ANode = nil then
      ANode := FindNode(0, AIndex - 1);
    Result := ANode <> nil;
  end;

var
  ANode: TACLTreeListNode;
begin
  AFound := CheckIncSearchColumn and FindNode(ANode);
  if AFound and OptionsBehavior.IncSearchAutoSelect then
    SetFocusedObject(ANode);
end;

function TACLTreeListSubClass.GetObjectChild(AObject: TObject): TObject;
var
  LLink: IACLTreeNodeLink;
begin
  if Supports(AObject, IACLTreeNodeLink, LLink) then
    Result := LLink.GetChild
  else
    Result := nil;
end;

function TACLTreeListSubClass.GetObjectParent(AObject: TObject): TObject;
var
  LLink: IACLTreeNodeLink;
begin
  if Supports(AObject, IACLTreeNodeLink, LLink) then
    Result := LLink.GetParent
  else
    Result := nil;
end;

function TACLTreeListSubClass.GetNearestVisible(AObject: TObject): TObject;
var
  LCell: TACLCompoundControlBaseContentCell;
begin
  Result := AObject;
  while (Result <> nil) and not ContentViewInfo.ViewItems.Find(Result, LCell) do
    Result := GetObjectParent(Result);
end;

function TACLTreeListSubClass.GetNextColumn(out AColumn: TACLTreeListColumn): Boolean;
begin
  if not (FocusedObject is TACLTreeListNode) then
    Exit(False);

  if FocusedColumn <> nil then
    AColumn := FocusedColumn
  else if Columns.Count > 0 then
    AColumn := Columns.First
  else
    AColumn := nil;

  if AColumn <> nil then
  repeat
    AColumn := AColumn.NextSibling;
  until (AColumn = nil) or AColumn.Visible;

  Result := AColumn <> nil;
end;

function TACLTreeListSubClass.GetNextObject(AObject: TObject; AKey: Word): TObject;

  function CanFocus(AData: TObject): Boolean;
  begin
    if AData is TACLTreeListGroup then
      Result := OptionsBehavior.GroupsFocus and not ((AKey = vkHome) and TACLTreeListGroup(AData).Expanded)
    else
      Result := True;
  end;

  function GetNextCellIndex(var ACellIndex: Integer; AKey: Word): Boolean;
  var
    LPrevCellIndex: Integer;
  begin
    LPrevCellIndex := ACellIndex;
    case AKey of
      vkDown:
        Inc(ACellIndex);
      vkUp:
        Dec(ACellIndex);
      vkNext, vkPrior:
        ACellIndex := acCalculateNextPageIndex(ACellIndex,
          ContentViewInfo.ViewItems.FirstVisible,
          ContentViewInfo.ViewItems.LastVisible, AKey = vkNext);
      vkEnd:
        ACellIndex := ContentViewInfo.ViewItems.Count - 1;
      vkHome:
        ACellIndex := 0;
    end;
    ACellIndex := MinMax(ACellIndex, 0, ContentViewInfo.ViewItems.Count - 1);
    Result := ACellIndex <> LPrevCellIndex;
  end;

var
  LCell: TACLCompoundControlBaseContentCell;
  LCellIndex: Integer;
begin
  Result := nil;
  if ContentViewInfo.ViewItems.Find(AObject, LCell) then
  begin
    LCellIndex := ContentViewInfo.ViewItems.IndexOf(LCell);
    GetNextCellIndex(LCellIndex, AKey);

    while not CanFocus(ContentViewInfo.ViewItems[LCellIndex].Data) do
    begin
      case AKey of
        vkHome, vkDown, vkNext:
          AKey := vkDown;
        vkEnd, vkUp, vkPrior:
          AKey := vkUp;
      end;
      if not GetNextCellIndex(LCellIndex, AKey) then
      begin
        LCellIndex := -1;
        Break;
      end;
    end;

    if InRange(LCellIndex, 0, ContentViewInfo.ViewItems.Count - 1) then
      Result := ContentViewInfo.ViewItems[LCellIndex].Data
    else
      Result := AObject;

    if not CanFocus(Result) then
      Result := nil;
  end;
end;

function TACLTreeListSubClass.GetPrevColumn(out AColumn: TACLTreeListColumn): Boolean;
begin
  AColumn := FocusedColumn;
  if AColumn <> nil then
  repeat
    AColumn := AColumn.PrevSibling;
  until (AColumn = nil) or AColumn.Visible;
  Result := AColumn <> nil;
end;

function TACLTreeListSubClass.IsMultiSelectMode: Boolean;
begin
  Result := OptionsSelection.MultiSelect;
end;

function TACLTreeListSubClass.IsMultiSelectOperation(AShift: TShiftState): Boolean;
begin
  Result := OptionsSelection.MultiSelect and ([ssShift, ssCtrl] * AShift <> []);
end;

function TACLTreeListSubClass.IsSelected(AObject: TObject): Boolean;
var
  ASelectable: IACLSelectableObject;
begin
  Result := Supports(AObject, IACLSelectableObject, ASelectable) and ASelectable.Selected;
end;

procedure TACLTreeListSubClass.ToggleCheckboxes;
var
  ACheckable: IACLCheckableObject;
begin
  BeginUpdate;
  try
    if Supports(FocusedObject, IACLCheckableObject, ACheckable) then
    try
      if ACheckable.CanCheck then
        ACheckable.Checked := not ACheckable.Checked;
      Selection.CheckState := TCheckBoxState.Create(ACheckable.Checked);
    finally
      ACheckable := nil;
    end;
  finally
    EndUpdate;
  end;
end;

procedure TACLTreeListSubClass.ToggleGroupExpanded(AGroup: TACLTreeListGroup; AShift: TShiftState);
var
  AState: Boolean;
  I: Integer;
begin
  if ssAlt in AShift then
  begin
    BeginLongOperation;
    BeginUpdate;
    try
      AState := AGroup.Expanded;
      for I := 0 to Groups.Count - 1 do
        Groups[I].Expanded := AState;
    finally
      EndUpdate;
      EndLongOperation;
    end;
  end
  else
    AGroup.Expanded := not AGroup.Expanded;
end;

procedure TACLTreeListSubClass.NavigateTo(AObject: TObject; AShift: TShiftState);
begin
  if (AObject <> nil) and (AObject <> RootNode) then
  begin
    if IsMultiSelectOperation(AShift) then
      SelectRange(FStartObject, AObject, AShift)
    else
      SetFocusedObject(AObject);
  end;
end;

procedure TACLTreeListSubClass.ProcessKeyDown(var AKey: Word; AShift: TShiftState);

  function TryExpand(AObject: TObject; AExpand: Boolean): Boolean;
  var
    LExpandable: IACLExpandableObject;
  begin
    Result := Supports(AObject, IACLExpandableObject, LExpandable) and 
      (LExpandable.CanToggle and (LExpandable.Expanded <> AExpand));
    if Result then
      LExpandable.Expanded := AExpand;
  end;
  
var
  LColumn: TACLTreeListColumn;
  LDelta: Integer;
begin
  case AKey of
    vkA: // A
      if [ssAlt, ssShift, ssCtrl] * AShift = [ssCtrl] then
      begin
        SelectAll;
        AKey := 0;
      end;

    vkAdd: // Num +
      if ssCtrl in AShift then
      begin
        if not OptionsView.Columns.AutoWidth then
          Columns.ApplyBestFit;
        AKey := 0;
      end;

    vkMultiply: // Num *
      begin
        SelectInvert;
        AKey := 0;
      end;

    vkShift:
      begin
        if (FStartObject = nil) then
          FStartObject := FocusedObject;
        if (FStartObject = nil) and (Selection.Count > 0) then
          FStartObject := GetNearestVisible(Selection.First);
      end;

    vkSpace:
      begin
        if not IncSearch.ProcessKey(AKey, AShift) then
          ToggleCheckboxes;
        AKey := 0;
      end;

    vkDelete:
      if OptionsBehavior.Deleting then
      begin
        DeleteSelected;
        AKey := 0;
      end;

    vkReturn, vkF2:
      if FocusedObject is TACLTreeListNode then
      begin
        StartEditing(TACLTreeListNode(FocusedObject), FocusedColumn);
        AKey := 0;
      end;

    vkLeft:
      if CheckFocusedObject then
      begin
        if OptionsSelection.FocusCell and GetPrevColumn(LColumn) then
          FocusedColumn := LColumn
        else if not TryExpand(FocusedObject, False) then
          NavigateTo(GetObjectParent(FocusedObject), AShift);
        AKey := 0;
      end;

    vkRight:
      if CheckFocusedObject then
      try
        if OptionsSelection.FocusCell and GetNextColumn(LColumn) then
          FocusedColumn := LColumn
        else if not TryExpand(FocusedObject, True) then
          NavigateTo(GetObjectChild(FocusedObject), AShift);
      finally
        AKey := 0;
      end;

    vkNext, vkPrior, vkUp, vkDown, vkHome, vkEnd:
      if acIsShiftPressed([ssShift, ssCtrl], AShift) then
      try
        if OptionsBehavior.DragSorting and (FocusedNode <> nil) then
        begin
          case AKey of
            vkUp:
              LDelta := IfThen(CanMoveSelected.Start > 0, -1);
            vkDown:
              LDelta := IfThen(CanMoveSelected.Finish > 0, 1);
            vkHome:
              LDelta := -CanMoveSelected.Start;
            vkEnd:
              LDelta := CanMoveSelected.Finish;
          else
            LDelta := 0;
          end;
          if LDelta <> 0 then
          begin
            MoveSelected(LDelta);
            MakeVisible(FocusedNode);
          end;
        end;
      finally
        AKey := 0;
      end
      else

      if CheckFocusedObject or (AKey in [vkEnd, vkNext]) and CheckFocusedObject then
      try
        BeginUpdate;
        try
          LColumn := FocusedColumn;
          NavigateTo(GetNextObject(FocusedObject, AKey), AShift);
          FocusedColumn := LColumn;
        finally
          EndUpdate;
        end;
        UpdateHotTrack(AShift);
      finally
        AKey := 0;
      end;
  end;
  if IncSearch.ProcessKey(AKey, AShift) then
    AKey := 0;
  inherited;
end;

procedure TACLTreeListSubClass.ProcessKeyPress(var AKey: WideChar);
begin
  if OptionsBehavior.IncSearchColumnIndex >= 0 then
    IncSearch.ProcessKey(AKey);
  inherited;
end;

procedure TACLTreeListSubClass.ProcessKeyUp(var AKey: Word; AShift: TShiftState);
begin
  case AKey of
    vkShift:
      FStartObject := nil;
  end;
  inherited;
end;

procedure TACLTreeListSubClass.ProcessContextPopup(var AHandled: Boolean);
begin
  inherited;
  if AHandled then
    Exit;
  if OptionsCustomizing.ColumnVisibility and (HitTest.HitAtColumn or HitTest.HitAtColumnBar) then
  begin
    ColumnCustomizationMenuShow(HitTest.Point);
    AHandled := True;
  end;
end;

procedure TACLTreeListSubClass.ProcessMouseClick(AShift: TShiftState);
begin
  if HitTest.HitAtColumn then
    ProcessMouseClickAtColumn(AShift, HitTest.Column)
  else if HitTest.HitAtGroup then
    ProcessMouseClickAtGroup(AShift, HitTest.Group)
  else if HitTest.HitAtNode then
    ProcessMouseClickAtNode(AShift, HitTest.Node)
  else
    inherited;
end;

procedure TACLTreeListSubClass.ProcessMouseClickAtColumn(
  AShift: TShiftState; AColumn: TACLTreeListColumn);
begin
  if HitTest.IsResizable and (LastClickCounter.Value > 1) then
    HitTest.Column.ApplyBestFit
  else
    if HitTest.IsCheckable then
      RootNode.ChildrenCheckState := TCheckBoxState.Create(RootNode.ChildrenCheckState <> cbChecked)
    else
      if not HitTest.IsResizable and not DoColumnClick(AColumn) then
      begin
        if OptionsBehavior.SortingMode <> tlsmDisabled then
          SortBy(AColumn, not (ssCtrl in AShift));
      end;
end;

procedure TACLTreeListSubClass.ProcessMouseClickAtGroup(
  AShift: TShiftState; AGroup: TACLTreeListGroup);
begin
  if HitTest.IsCheckable then
    ToggleChecked(AGroup)
  else
    if HitTest.IsExpandable then
    begin
      if ssAlt in AShift then
        Groups.SetExpanded(not AGroup.Expanded)
      else
        ToggleExpanded(AGroup);
    end
    else
      if LastClickCounter.Value > 1 then
      begin
        ToggleGroupExpanded(AGroup, AShift);
        if not OptionsBehavior.GroupsFocusOnClick and AGroup.Expanded then
          SetFocusedObject(AGroup.Links.First);
      end;
end;

procedure TACLTreeListSubClass.ProcessMouseClickAtNode(
  AShift: TShiftState; ANode: TACLTreeListNode);
begin
  if HitTest.IsCheckable then
    ToggleChecked(ANode)
  else
    if HitTest.IsExpandable then
    begin
      if ssAlt in AShift then
        ANode.Parent.ExpandCollapseChildren(not ANode.Expanded, ANode.Expanded)
      else
        ToggleExpanded(ANode);
    end
    else
      if LastClickCounter.Value > 1 then
      begin
        if OptionsBehavior.EditingStartingMode = esmOnDoubleClick then
          StartEditing(ANode, HitTest.Column);
        if not EditingController.IsEditing then
        begin
          if not DoNodeDblClicked(ANode) then
            ToggleExpanded(ANode);
        end;
      end;
end;

procedure TACLTreeListSubClass.ProcessMouseDown(AButton: TMouseButton; AShift: TShiftState);
begin
  inherited;
  FWasSelected := False;
  if not HitTest.HasAction then
  begin
    if Supports(HitTest.HitObject, IACLSelectableObject) then
      SelectOnMouseDown(AButton, AShift)
    else
      if (AButton = mbLeft) and HitTest.HitAtContentArea then
      begin
        if OptionsBehavior.AllowDefocus then
          SelectNone
        else
          SetFocusedObject(FocusedObject, True, False);
      end;
  end;
end;

procedure TACLTreeListSubClass.ProcessMouseUp(AButton: TMouseButton; AShift: TShiftState);
begin
  if (AButton = mbLeft) and (HitTest.HitObject = PressedObject) and not DragAndDropController.IsActive then
  begin
    if FWasSelected then
    begin
      if not IsMultiSelectOperation(AShift) then
      begin
        if not (HitTest.HitAtNode and EditingController.IsEditing(HitTest.Node)) then
          SetFocusedObject(HitTest.HitObject, True, not HitTest.HasAction);
      end;
    end;
    if OptionsBehavior.Editing and HitTest.HitAtNode and HitTest.IsText then
      case OptionsBehavior.EditingStartingMode of
        esmOnSingleClick:
          EditingController.Start(HitTest.Node, HitTest.Column);
        esmOnSingleDelayedClick:
          EditingController.Start(HitTest.Node, HitTest.Column, True);
      end;
  end;
  FWasSelected := False;
  inherited;
end;

procedure TACLTreeListSubClass.ProcessMouseWheel(ADirection: TACLMouseWheelDirection; AShift: TShiftState);
var
  LCount: Integer;
begin
  LCount := TACLMouseWheel.GetScrollLines(AShift);
  if ssShift in AShift then
  begin
    while LCount > 0 do
    begin
      ScrollHorizontally(TACLMouseWheel.DirectionToScrollCode[ADirection]);
      Dec(LCount);
    end
  end
  else
  begin
    if OptionsBehavior.MouseWheelScrollLines > 0 then
      LCount := OptionsBehavior.MouseWheelScrollLines;
    ScrollByLines(LCount, ADirection);
  end;
end;

function TACLTreeListSubClass.CalculateBestFit(AColumn: TACLTreeListColumn): Integer;
var
  LColumn: TACLTreeListColumnViewInfo;
begin
  if ViewInfo.Content.ColumnBarViewInfo.GetColumnViewInfo(AColumn, LColumn) then
  begin
    BeginLongOperation;
    try
      Result := dpiRevert(LColumn.CalculateBestFit, CurrentDpi);
    finally
      EndLongOperation;
    end;
  end
  else
    Result := AColumn.Width;
end;

function TACLTreeListSubClass.CanMoveSelected: TACLRange;
var
  LNode: TACLTreeListNode;
  LRoot: TACLTreeListNode;
  I: Integer;
begin
  if (FocusedNode = nil) or (SelectedCount = 0) then
    Exit(TACLRange.Create(0, 0));

  Result := TACLRange.Create(MaxInt, 0);
  LRoot := FocusedNode.Parent;
  for I := 0 to SelectedCount - 1 do
  begin
    LNode := Selection.Items[I];
    if LNode.Parent <> LRoot then
      Exit(TACLRange.Create(0, 0));
    Result.Inflate(LNode.Index);
  end;
  Result.Finish := LRoot.ChildrenCount - 1 - Result.Finish;
end;

function TACLTreeListSubClass.ColumnsCanCustomizeOrder: Boolean;
begin
  Result := OptionsCustomizing.ColumnOrder;
end;

function TACLTreeListSubClass.ColumnsCanCustomizeVisibility: Boolean;
begin
  Result := OptionsCustomizing.ColumnVisibility;
end;

function TACLTreeListSubClass.GetAbsoluteVisibleNodes: TACLTreeListNodeList;
begin
  Result := ViewInfo.Content.AbsoluteVisibleNodes;
end;

function TACLTreeListSubClass.GetAutoCheckParents: Boolean;
begin
  Result := OptionsBehavior.AutoCheckParents;
end;

function TACLTreeListSubClass.GetAutoCheckChildren: Boolean;
begin
  Result := OptionsBehavior.AutoCheckChildren;
end;

function TACLTreeListSubClass.GetGroupByList: TACLTreeListColumnList;
begin
  Result := Sorter.GroupBy;
end;

function TACLTreeListSubClass.GetObject: TPersistent;
begin
  Result := Self;
end;

function TACLTreeListSubClass.GetRootNode: TACLTreeListNode;
begin
  if FRootNode = nil then
  begin
    FRootNode := CreateNode;
    FRootNode.HasChildren := True;
    TACLTreeListNodeAccess(FRootNode).FExpanded := True;
  end;
  Result := FRootNode;
end;

function TACLTreeListSubClass.GetSortByList: TACLTreeListColumnList;
begin
  Result := Sorter.SortBy;
end;

procedure TACLTreeListSubClass.GroupRemoving(AGroup: TACLTreeListGroup);
begin
  DragAndDropController.Removing(AGroup);
  if AGroup = HoveredObject then
    SetHoveredObject(nil);
  if AGroup = FocusedObject then
    FocusedObject := nil;
  if AGroup = PressedObject then
    PressedObject := nil;
end;

procedure TACLTreeListSubClass.NodeRemoving(ANode: TACLTreeListNode);
var
  LNewFocusedObject: TObject;
begin
  DragAndDropController.Removing(ANode);
  if Selection.RemoveItem(ANode, FromEnd) >= 0 then
    Changed([tlcnSelection]);
  if ANode = HoveredObject then
    SetHoveredObject(nil);
  if ANode = PressedObject then
    PressedObject := nil;
  if ANode = FocusedObject then
  begin
    if IsDestroying then
      LNewFocusedObject := nil
    else
    begin
      LNewFocusedObject := ANode.NextSibling;
      if LNewFocusedObject = nil then
        LNewFocusedObject := ANode.PrevSibling;
      if LNewFocusedObject = nil then
        LNewFocusedObject := GetObjectParent(ANode);
      if LNewFocusedObject = RootNode then
        LNewFocusedObject := nil;
    end;
    SetFocusedObject(LNewFocusedObject);
  end;

  TACLTreeListNodeAccess(ANode).Parent := nil;
  TACLTreeListNodeAccess(ANode).SetGroup(nil);

  if Assigned(OnNodeDeleted) then
    OnNodeDeleted(Self, ANode);
end;

procedure TACLTreeListSubClass.NodeSetSelected(ANode: TACLTreeListNode; var AValue: Boolean);
begin
  BeginUpdate;
  try
    AValue := AValue and EnabledContent;
    if AValue then
    begin
      if not OptionsSelection.MultiSelect then
        SelectNone;
      Selection.Add(ANode);
    end
    else
      Selection.RemoveItem(ANode, FromEnd);

    Changed([cccnContent, tlcnSelection]);
  finally
    EndUpdate;
  end;
end;

procedure TACLTreeListSubClass.NodeValuesChanged(AColumnIndex: Integer = -1);
var
  LChanges: TIntegerSet;
begin
  LChanges := [cccnContent, tlcnData];
  if Sorter.IsGroupedByColumn(AColumnIndex) then
    Include(LChanges, tlcnGrouping);
  if Sorter.IsSortedByColumn(AColumnIndex) then
    Include(LChanges, tlcnSorting);
  Changed(LChanges);
end;

function TACLTreeListSubClass.QueryChildInterface(AChild: TObject; const IID: TGUID; var Obj): HRESULT;
var
  LCell: TACLCompoundControlBaseContentCell;
begin
  if ContentViewInfo.ViewItems.Find(AChild, LCell) and Supports(LCell, IID, Obj) then
    Result := S_OK
  else
    Result := E_NOINTERFACE;
end;

function TACLTreeListSubClass.GetContentViewInfo: TACLTreeListContentViewInfo;
begin
  Result := ViewInfo.Content;
end;

function TACLTreeListSubClass.GetDragAndDropController: TACLTreeListDragAndDropController;
begin
  Result := inherited DragAndDropController as TACLTreeListDragAndDropController;
end;

function TACLTreeListSubClass.GetFocusedGroup: TACLTreeListGroup;
begin
  if FocusedObject is TACLTreeListGroup then
    Result := TACLTreeListGroup(FocusedObject)
  else
    Result := nil;
end;

function TACLTreeListSubClass.GetFocusedNode: TACLTreeListNode;
begin
  if FocusedObject is TACLTreeListNode then
    Result := TACLTreeListNode(FocusedObject)
  else if FocusedObject is TACLTreeListGroup then
    Result := TACLTreeListGroup(FocusedObject).Links.First
  else if SelectedCount > 0 then
    Result := Selected[0]
  else
    Result := nil;
end;

function TACLTreeListSubClass.GetFocusedNodeData: Pointer;
begin
  if FocusedNode <> nil then
    Result := FocusedNode.Data
  else
    Result := nil;
end;

function TACLTreeListSubClass.GetGroup(Index: Integer): TACLTreeListGroup;
begin
  Result := Groups[Index];
end;

function TACLTreeListSubClass.GetGroupCount: Integer;
begin
  Result := Groups.Count;
end;

function TACLTreeListSubClass.GetHasSelection: Boolean;
begin
  Result := (SelectedCount > 0) and (FocusedNode <> nil);
end;

function TACLTreeListSubClass.GetHitTest: TACLTreeListHitTest;
begin
  Result := TACLTreeListHitTest(inherited HitTest);
end;

function TACLTreeListSubClass.GetSelected(Index: Integer): TACLTreeListNode;
begin
  Result := Selection.List[Index];
end;

function TACLTreeListSubClass.GetSelectedCheckState: TCheckBoxState;
begin
  Result := Selection.CheckState;
end;

function TACLTreeListSubClass.GetSelectedCount: Integer;
begin
  Result := Selection.Count;
end;

function TACLTreeListSubClass.GetSorter: TACLTreeListSorter;
begin
  if FSorter = nil then
    FSorter := CreateSorter;
  Result := FSorter;
end;

function TACLTreeListSubClass.GetViewInfo: TACLTreeListViewInfo;
begin
  Result := inherited ViewInfo as TACLTreeListViewInfo
end;

function TACLTreeListSubClass.GetViewport: TPoint;
begin
  Result := ViewInfo.Content.Viewport;
end;

function TACLTreeListSubClass.GetVisibleScrolls: TACLVisibleScrollBars;
begin
  Result := ViewInfo.Content.VisibleScrollBars;
end;

procedure TACLTreeListSubClass.SetColumns(AValue: TACLTreeListColumns);
begin
  FColumns.Assign(AValue);
end;

procedure TACLTreeListSubClass.SetFocusedColumn(AValue: TACLTreeListColumn);
begin
  if not EnabledContent then
    AValue := nil;
  if (AValue <> nil) and not AValue.Visible then
    AValue := nil;
  if FFocusedColumn <> AValue then
  begin
    BeginUpdate;
    try
      FFocusedColumn := AValue;
      Changed([cccnContent, tlcnFocusedColumn]);
      if FocusedColumn <> nil then
        Changed([tlcnMakeVisible]);
    finally
      EndUpdate;
    end;
  end;
end;

procedure TACLTreeListSubClass.SetFocusedGroup(AValue: TACLTreeListGroup);
begin
  SetFocusedObject(AValue);
end;

procedure TACLTreeListSubClass.SetFocusedNode(AValue: TACLTreeListNode);
begin
  SetFocusedObject(AValue);
end;

procedure TACLTreeListSubClass.SetFocusedNodeData(const Value: Pointer);
begin
  FocusedNode := RootNode.Find(Value);
end;

procedure TACLTreeListSubClass.SetFocusedObject(AValue: TObject);
begin
  if FocusedObject <> AValue then
    SetFocusedObject(AValue, True);
end;

procedure TACLTreeListSubClass.SetOnGetNodeClass(const Value: TACLTreeListGetNodeClassEvent);
begin
  if @FOnGetNodeClass <> @Value then
  begin
    if Assigned(Value) then
    begin
      if (FRootNode <> nil) and FRootNode.ChildrenLoaded and (FRootNode.ChildrenCount > 0) then
        raise EInvalidOperation.Create(sErrorCannotChangeNodeClass);
    end;
    FOnGetNodeClass := Value;
    FreeAndNil(FRootNode);
    FNodeClass := nil;
    Changed([cccnStruct]);
  end;
end;

procedure TACLTreeListSubClass.SetOptionsBehavior(AValue: TACLTreeListOptionsBehavior);
begin
  FOptionsBehavior.Assign(AValue);
end;

procedure TACLTreeListSubClass.SetOptionsCustomizing(AValue: TACLTreeListOptionsCustomizing);
begin
  FOptionsCustomizing.Assign(AValue);
end;

procedure TACLTreeListSubClass.SetOptionsSelection(AValue: TACLTreeListOptionsSelection);
begin
  FOptionsSelection.Assign(AValue);
end;

procedure TACLTreeListSubClass.SetOptionsView(AValue: TACLTreeListOptionsView);
begin
  FOptionsView.Assign(AValue);
end;

procedure TACLTreeListSubClass.SetStyleInplaceEdit(AValue: TACLStyleEdit);
begin
  FStyleInplaceEdit.Assign(AValue);
end;

procedure TACLTreeListSubClass.SetStyleInplaceEditButton(AValue: TACLStyleEditButton);
begin
  FStyleInplaceEditButton.Assign(AValue);
end;

procedure TACLTreeListSubClass.SetStyleMenu(AValue: TACLStylePopupMenu);
begin
  FStyleMenu.Assign(AValue);
end;

procedure TACLTreeListSubClass.SetStyle(AValue: TACLStyleTreeList);
begin
  FStyleTreeList.Assign(AValue);
end;

procedure TACLTreeListSubClass.SetViewport(const AValue: TPoint);
begin
  ViewInfo.Content.Viewport := AValue;
end;

end.
