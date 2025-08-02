{$MINENUMSIZE 4}

unit WMEditor;

interface

uses
{$IFDEF CLR}
  System.Runtime.InteropServices, System.Collections, System.Text, ActiveX,
{$ENDIF}
  Winapi.Messages, Winapi.Windows, System.SysUtils, Winapi.CommCtrl, Vcl.Forms, Vcl.Controls, Vcl.Menus,
  Vcl.Graphics, Vcl.StdCtrls, Winapi.RichEdit, Vcl.ToolWin, Vcl.ImgList, System.Classes, Vcl.ExtCtrls, Vcl.ListActns,
  Winapi.ShlObj, Vcl.Themes, Vcl.GraphUtil, Vcl.Olectnrs, System.UITypes, System.Win.ComObj, System.Contnrs, tom_TLB, Dialogs;

resourcestring
  sWMEditorInsertError = 'WMEditor line insertion error';
  sWMEditorLoadFail = 'Failed to Load Stream';
  sWMEditorSaveFail = 'Failed to Save Stream';

const
{ Underline types }

  CFU_CF1UNDERLINE            = $FF;    { map charformat's bit underline to CF2. }
  CFU_INVERT                  = $FE;    { For IME composition fake a selection. }

  { Winapi.RichEdit undefined }
  {---------------------------}
  CFU_UNDERLINEDASH            = $05;
  CFU_UNDERLINEDASHDOT         = $06;
  CFU_UNDERLINEDASHDOTDOT      = $07;
  CFU_UNDERLINEWAVE            = $08;
  CFU_UNDERLINETHICK           = $09;
  CFU_UNDERLINEHAIRLINE        = $0A;
  CFU_UNDERLINEDOUBLEWAVE      = $0B;
  CFU_UNDERLINEHEAVYWAVE       = $0C;
  CFU_UNDERLINELONGDASH        = $0D;
  CFU_UNDERLINETHICKDASH       = $0E;
  CFU_UNDERLINETHICKDASHDOT    = $0F;
  CFU_UNDERLINETHICKDASHDOTDOT = $10;
  CFU_UNDERLINETHICKDOTTED     = $11;
  CFU_UNDERLINETHICKLONGDASH   = $12;
  {---------------------------}

  CFU_UNDERLINEDOTTED         = $04;     { (*) displayed as ordinary underline	 }
  CFU_UNDERLINEDOUBLE         = $03;     { (*) displayed as ordinary underline	 }
  CFU_UNDERLINEWORD           = $02;     { (*) displayed as ordinary underline	 }
  CFU_UNDERLINE               = $01;
  CFU_UNDERLINENONE           = $00;

{ Word break const }
  { Word break message }
  WB_CLASS_WHITESPACE = $00;
  WB_CLASS_LINEBREAK  = $01;
  WB_CLASS_DELIMITER  = $02;
  WB_CLASS_NORMALCHAR = $03;

  WBF_CLASS           = $0000000F;
  WBF_ISWHITE         = $00000010;
  WBF_BREAKLINE       = $00000020;
  WBF_BREAKAFTER      = $00000040;

  WBC_WHITESPACE: Set of Char = [#9, #32];
  WBC_DELIMITERS: Set of Char = [' '];//['"', '[', ']', '(', ')', ';', ',','.', '\', ''''];
  WBC_LINEBREAKERS: Set of Char = [#10, #13];

  { Place object at selection }

  REO_CP_SELECTION = ULONG(-1);

  { Use character position to specify object instead of index }

  REO_IOB_SELECTION = ULONG(-1);
  REO_IOB_USE_CP = ULONG(-2);

  { Object flags }

  REO_NULL = $00000000; { No flags                         }
  REO_READWRITEMASK = $0000003F; { Mask out RO bits                 }
  REO_DONTNEEDPALETTE = $00000020; { Object doesn't need palette      }
  REO_BLANK = $00000010; { Object is blank                  }
  REO_DYNAMICSIZE = $00000008; { Object defines size always       }
  REO_INVERTEDSELECT = $00000004; { Object drawn all inverted if sel }
  REO_BELOWBASELINE = $00000002; { Object sits below the baseline   }
  REO_RESIZABLE = $00000001; { Object may be resized            }
  REO_LINK = $80000000; { Object is a link (RO)            }
  REO_STATIC = $40000000; { Object is static (RO)            }
  REO_SELECTED = $08000000; { Object selected (RO)             }
  REO_OPEN = $04000000; { Object open in its server (RO)   }
  REO_INPLACEACTIVE = $02000000; { Object in place active (RO)      }
  REO_HILITED = $01000000; { Object is to be hilited (RO)     }
  REO_LINKAVAILABLE = $00800000; { Link believed available (RO)     }
  REO_GETMETAFILE = $00400000; { Object requires metafile (RO)    }

  { Flags for IRichEditOle.GetClipboardData,   }
  { IRichEditOleCallback.GetClipboardData and  }
  { IRichEditOleCallback.QueryAcceptData       }

  RECO_PASTE = $00000000; { paste from clipboard  }
  RECO_DROP  = $00000001; { drop                  }
  RECO_COPY  = $00000002; { copy to the clipboard }
  RECO_CUT   = $00000003; { cut to the clipboard  }
  RECO_DRAG  = $00000004; { drag                  }

type

{ TTextAttributes }

  TWMCustomEditor = class;

  TAttributeType = (atSelected, atDefaultText);
  TConsistentAttribute = (caBold, caColor, caFace, caItalic,
    caSize, caStrikeOut, caUnderline, caProtected);
  TConsistentAttributes = set of TConsistentAttribute;

  TTextAttributes = class(TPersistent)
  private
    FEditor: TWMCustomEditor;
    FType: TAttributeType;
    procedure GetAttributes(var Format: TCharFormat2);
    function GetCharset: TFontCharset;
    function GetColor: TColor;
    function GetConsistentAttributes: TConsistentAttributes;
    function GetHeight: Integer;
    function GetName: TFontName;
    function GetPitch: TFontPitch;
    function GetProtected: Boolean;
    function GetSize: Integer;
    function GetStyle: TFontStyles;

    function GetUnderLineStyle: Byte;

    procedure SetAttributes(var Format: TCharFormat2);
    procedure SetCharset(Value: TFontCharset);
    procedure SetColor(Value: TColor);
    procedure SetHeight(Value: Integer);
    procedure SetName(Value: TFontName);
    procedure SetPitch(Value: TFontPitch);
    procedure SetProtected(Value: Boolean);
    procedure SetSize(Value: Integer);
    procedure SetStyle(Value: TFontStyles);

    procedure SetUnderLineStyle(Value: Byte);
  protected
    procedure InitFormat(var Format: TCharFormat2);
    procedure AssignTo(Dest: TPersistent); override;
  public
    constructor Create(AOwner: TWMCustomEditor; AttributeType: TAttributeType);
    procedure Assign(Source: TPersistent); override;
    property Charset: TFontCharset read GetCharset write SetCharset;
    property Color: TColor read GetColor write SetColor;
    property ConsistentAttributes: TConsistentAttributes read GetConsistentAttributes;
    property Name: TFontName read GetName write SetName;
    property Pitch: TFontPitch read GetPitch write SetPitch;
    property Protected: Boolean read GetProtected write SetProtected;
    property Size: Integer read GetSize write SetSize;
    property Style: TFontStyles read GetStyle write SetStyle;
    property Height: Integer read GetHeight write SetHeight;

    property UnderLineStyle: Byte read GetUnderLineStyle write SetUnderLineStyle;
  end;

{ TParaAttributes }

  TNumberingStyle = (nsNone, nsBullet);
  TLineSpacingRule = (lsSingle, lsOneAndHalf, lsDouble, lsSpecifiedOrMore,
    lsSpecified, lsMultiple);

  TParaAttributes = class(TPersistent)
  private
    FEditor: TWMCustomEditor;
    procedure GetAttributes(var Paragraph: TParaFormat2);
    function GetAlignment: TAlignment;
    function GetFirstIndent: Longint;
    function GetLeftIndent: Longint;
    function GetRightIndent: Longint;
    function GetNumbering: TNumberingStyle;
    function GetTab(Index: Byte): Longint;
    function GetTabCount: Integer;

    function GetLineSpacing: Longint;
    function GetLineSpacingRule: TLineSpacingRule;

    procedure InitPara(var Paragraph: TParaFormat2);
    procedure SetAlignment(Value: TAlignment);
    procedure SetAttributes(var Paragraph: TParaFormat2);
    procedure SetFirstIndent(Value: Longint);
    procedure SetLeftIndent(Value: Longint);
    procedure SetRightIndent(Value: Longint);
    procedure SetNumbering(Value: TNumberingStyle);
    procedure SetTab(Index: Byte; Value: Longint);
    procedure SetTabCount(Value: Integer);

    procedure SetLineSpacing(Value: Longint);
    procedure SetLineSpacingRule(Value: TLineSpacingRule);
  public
    constructor Create(AOwner: TWMCustomEditor);
    procedure Assign(Source: TPersistent); override;
    property Alignment: TAlignment read GetAlignment write SetAlignment;
    property FirstIndent: Longint read GetFirstIndent write SetFirstIndent;
    property LeftIndent: Longint read GetLeftIndent write SetLeftIndent;
    property Numbering: TNumberingStyle read GetNumbering write SetNumbering;
    property RightIndent: Longint read GetRightIndent write SetRightIndent;
    property Tab[Index: Byte]: Longint read GetTab write SetTab;
    property TabCount: Integer read GetTabCount write SetTabCount;

    property LineSpacing: Longint read GetLineSpacing write SetLineSpacing;
    property LineSpacingRule: TLineSpacingRule read GetLineSpacingRule write SetLineSpacingRule;
  end;

{ TGutterAttributes }

  TGutterAttributes = class(TPersistent)
  private
    FEditor: TWMCustomEditor;
    FColor: TColor;
    FDivisionColor: TColor;
    FDivisionVisible: Boolean;
    FFont: TFont;
    FWidth: Integer;
    FVisible: Boolean;
    procedure SetColor(Value: TColor);
    procedure SetDivisionColor(Value: TColor);
    procedure SetDivisionVisible(Value: Boolean);
    procedure SetFont(Value: TFont);
    procedure SetWidth(Value: Integer);
    procedure SetVisible(Value: Boolean);
  public
    constructor Create(AOwner: TWMCustomEditor);
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;
    procedure ApplyChanged(Active: Boolean);
  published
    property Color: TColor read FColor write SetColor;
    property DivisionColor: TColor read FDivisionColor write SetDivisionColor;
    property DivisionVisible: Boolean read FDivisionVisible write SetDivisionVisible;
    property Font: TFont read FFont write SetFont;
    property Width: Integer read FWidth write SetWidth;
    property Visible: Boolean read FVisible write SetVisible;
  end;

  TGutters = class;

  TGutter = class(TCollectionItem)
  private
    FID: Integer;
    FCaption: String;
    FCharPos: Integer;
    FLineNo: Integer;
    FLines: TStrings;
    FSelected: Boolean;

    FUndoStack: TStack;
    FRedoStack: TStack;

    procedure SetID(Value: Integer);
    procedure SetCaption(Value: String);
//    procedure SetCharPos(Value: Integer);
    procedure SetLineNo(Value: Integer);
    procedure SetLines(Value: TStrings);
    procedure SetSelected(Value: Boolean);
  protected
    function GetEditor: TWMCustomEditor;
    procedure SetIndex(Value: Integer); override;
  public
    constructor Create(ACollection: TCollection); override;
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;

    property CharPos: Integer read FCharPos;
  published
    property ID: Integer read FID write SetID;
    property LineNo: Integer read FLineNo write SetLineNo;
    property Caption: String read FCaption write SetCaption;
    property Lines: TStrings read FLines write SetLines;
    property Selected: Boolean read FSelected write SetSelected;
  end;

  TGutterClass = class of TGutter;

  TGutters = class(TCollection)
  private
    FEditor: TWMCustomEditor;
    function GetGutter(Index: Integer): TGutter;
    procedure SetGutter(Index: Integer; Value: TGutter);
  protected
    function GetOwner: TPersistent; override;
    procedure Update(Item: TCollectionItem); override;

    function Compare(Item1, Item2: TGutter): Integer; virtual;
    procedure QuickSort(L, R: Integer);
  public
    constructor Create(AEditor: TWMCustomEditor; AGutterClass: TGutterClass);
    function Add: TGutter; overload;
//    function Add(AMediaProperty: TMediaProperty): TGutter; overload;
    procedure Delete(Index: Integer);

    procedure Sort;
    procedure Undo(Index: Integer);
    procedure Redo(Index: Integer);

    property Editor: TWMCustomEditor read FEditor;
    property Items[Index: Integer]: TGutter read GetGutter write SetGutter; Default;
  end;

{ TLineLimitAttributes }

  TLineLimitAttributes = class(TPersistent)
  private
    FEditor: TWMCustomEditor;
    FColor: TColor;
    FDivisionColor: TColor;
    FDivisionVisible: Boolean;
    FLimitWidth: Integer;
    FLimitEnabled: Boolean;
    FVisible: Boolean;
    procedure SetColor(Value: TColor);
    procedure SetDivisionColor(Value: TColor);
    procedure SetDivisionVisible(Value: Boolean);
    procedure SetLimitWidth(Value: Integer);
    procedure SetLimitEnabled(Value: Boolean);
    procedure SetVisible(Value: Boolean);
  public
    constructor Create(AOwner: TWMCustomEditor);
    procedure Assign(Source: TPersistent); override;
    procedure ApplyChanged(Active: Boolean);
  published
    property Color: TColor read FColor write SetColor;
    property DivisionColor: TColor read FDivisionColor write SetDivisionColor;
    property DivisionVisible: Boolean read FDivisionVisible write SetDivisionVisible;
    property LimitWidth: Integer read FLimitWidth write SetLimitWidth;
    property LimitEnabled: Boolean read FLimitEnabled write SetLimitEnabled;
    property Visible: Boolean read FVisible write SetVisible;
  end;

{ TWMCustomEditor }

  TWMEditorResizeEvent = procedure(Sender: TObject; Rect: TRect) of object;
  TWMEditorProtectChange = procedure(Sender: TObject;
    StartPos, EndPos: Integer; var AllowChange: Boolean) of object;
  TWMEditorSaveClipboard = procedure(Sender: TObject;
    NumObjects, NumChars: Integer; var SaveClipboard: Boolean) of object;
  TSearchType = (stWholeWord, stMatchCase);
  TSearchTypes = set of TSearchType;

  TWordBreakType = (wbWord, wbCharacter);

  TConversionBuffer = TBytes;

  TConversion = class(TObject)
  public
    constructor Create; virtual;
    function ConvertReadStream(Stream: TStream; Buffer: TConversionBuffer; BufSize: Integer): Integer; virtual;
    function ConvertWriteStream(Stream: TStream; Buffer: TConversionBuffer; BufSize: Integer): Integer; virtual;
  end;

  TConversionClass = class of TConversion;

{$IFNDEF CLR}
  PConversionFormat = ^TConversionFormat;
{$ENDIF}
  TConversionFormat = record
    ConversionClass: TConversionClass;
    Extension: string;
  end;

{$IFNDEF CLR}
  PWMEditorStreamInfo = ^TWMEditorStreamInfo;
{$ENDIF}
  TWMEditorStreamInfo = record
    Converter: TConversion;
    Stream: TStream;
    PlainText: Boolean;
    Encoding: TEncoding;
  end;

  TUndoName = (unUnknown, unTyping, unDelete, unDragDrop, unCut, unPaste);

  TWMCustomEditor = class(TCustomMemo)
  private
    FHideScrollBars: Boolean;
    FSelAttributes: TTextAttributes;
    FDefAttributes: TTextAttributes;
    FParagraph: TParaAttributes;
    FOldParaAlignment: TAlignment;
    FScreenLogPixels: Integer;
    FWMEditorStrings: TStrings;
    FMemStream: TMemoryStream;
    FOnSelChange: TNotifyEvent;
    FHideSelection: Boolean;
    FModified: Boolean;
    FDefaultConverter: TConversionClass;
    FOnResizeRequest: TWMEditorResizeEvent;
    FOnProtectChange: TWMEditorProtectChange;
    FOnSaveClipboard: TWMEditorSaveClipboard;
    FPageRect: TRect;
    FOldSelLength: Integer;
    FOldSelStart: Integer;

    FCanvas: TControlCanvas;
    FGutterAttributes: TGutterAttributes;
    FLineLimitAttributes: TLineLimitAttributes;

    FOrgWordBreakProc : Pointer;
    FNewWordBreakProc : Pointer;
    FWordBreakType: TWordBreakType;

    FRichEditOle: IUnknown;
    FTextDocument: ITextDocument;
    FUndoEnabled: Boolean;
    FAllowInPlace: Boolean;
    FAllowObjects: Boolean;
    FCallback: TObject;

    FGutters: TGutters;
    FOldText: TCaption;
    FOldLineCount: Integer;

    FPastePosStack: TStack;
    FPasteExecFlag: Boolean;

    class constructor Create;
    class destructor Destroy;
    procedure CMBiDiModeChanged(var Message: TMessage); message CM_BIDIMODECHANGED;
    procedure CMColorChanged(var Message: TMessage); message CM_COLORCHANGED;
    procedure CMFontChanged(var Message: TMessage); message CM_FONTCHANGED;

    procedure CMChange(var Message: TMessage); message CM_CHANGED;

    procedure CNCommand(var Message: TWMCommand); message CN_COMMAND;
    procedure CNNotify(var Message: TWMNotifyRE); message CN_NOTIFY;
    function GetActiveLineNo: DWORD;
    function GetPlainText: Boolean;
    function ProtectChange(StartPos, EndPos: Integer): Boolean;
    function SaveClipboard(NumObj, NumChars: Integer): Boolean;

    function GetCanRedo: Boolean;
    function GetCanPaste: Boolean;
    function GetRedoName: TUndoName;
    function GetUndoName: TUndoName;
    function GetCurLineCount: Integer;

    procedure SetHideScrollBars(Value: Boolean);
    procedure SetHideSelection(Value: Boolean);
    procedure SetPlainText(Value: Boolean);
    procedure SetEditorStrings(Value: TStrings);
    procedure SetDefAttributes(Value: TTextAttributes);
    procedure SetSelAttributes(Value: TTextAttributes);

    procedure SetGutterAttributes(Value: TGutterAttributes);
    procedure SetLineLimitAttributes(Value: TLineLimitAttributes);
    procedure SetWordBreakType(Value: TWordBreakType);
    procedure SetUndoEnabled(Value: Boolean);
    procedure SetAllowObjects(Value: Boolean);
    procedure SetUIActive(Active: Boolean);

    procedure SetGutters(Value: TGutters);

    procedure WMNCDestroy(var Message: TWMNCDestroy); message WM_NCDESTROY;
    procedure WMSetCursor(var Message: TWMSetCursor); message WM_SETCURSOR;
    procedure WMPaint(var Message: TWMPaint); message WM_PAINT;
    procedure WMSetFont(var Message: TWMSetFont); message WM_SETFONT;
    procedure WMRButtonUp(var Message: TWMRButtonUp); message WM_RBUTTONUP;

    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure WMSize(var Message: TWMSize); message WM_SIZE;
    procedure WMVScroll(var Message: TWMVScroll); message WM_VSCROLL;
    procedure WMLButtonDown(var Message: TWMLButtonDown); message WM_LBUTTONDOWN;
    procedure WMLButtonDblClk(var Message: TWMMouse); message WM_LBUTTONDBLCLK;
    procedure WMPaste(var Message: TWMPaste); message WM_PASTE;
    procedure WMUndo(var Message: TWMUndo); message WM_UNDO;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure CreateWnd; override;
    procedure DestroyWnd; override;
    procedure RequestSize(const Rect: TRect); virtual;
    procedure SelectionChange; dynamic;
    procedure DoSetMaxLength(Value: Integer); override;
    function GetCaretPos: TPoint; override;
    procedure SetCaretPos(const Value: TPoint); override;
    function GetSelLength: Integer; override;
    function GetSelStart: Integer; override;
    function GetSelText: string; override;
    procedure SetSelLength(Value: Integer); override;
    procedure SetSelStart(Value: Integer); override;

    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure KeyUp(var Key: Word; Shift: TShiftState); override;
    procedure KeyPress(var Key: Char); override;

    property HideSelection: Boolean read FHideSelection write SetHideSelection default True;
    property HideScrollBars: Boolean read FHideScrollBars
      write SetHideScrollBars default True;
    property Lines: TStrings read FWMEditorStrings write SetEditorStrings;
    property OnSaveClipboard: TWMEditorSaveClipboard read FOnSaveClipboard
      write FOnSaveClipboard;
    property OnSelectionChange: TNotifyEvent read FOnSelChange write FOnSelChange;
    property OnProtectChange: TWMEditorProtectChange read FOnProtectChange
      write FOnProtectChange;
    property OnResizeRequest: TWMEditorResizeEvent read FOnResizeRequest
      write FOnResizeRequest;
    property PlainText: Boolean read GetPlainText write SetPlainText default False;

    property AllowInPlace: Boolean read FAllowInPlace write FAllowInPlace default True;
    property AllowObjects: Boolean read FAllowObjects write SetAllowObjects default True;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Clear; override;
    function FindText(const SearchStr: string;
      StartPos, Length: Integer; Options: TSearchTypes): Integer;
    procedure Print(const Caption: string); virtual;
    class procedure RegisterConversionFormat(const AExtension: string;
      AConversionClass: TConversionClass);
{$IFDEF CLR}
    function GetSelTextBuf(var Buffer: string; BufSize: Integer): Integer;
{$ELSE}
    function GetSelTextBuf(Buffer: PChar; BufSize: Integer): Integer; override;
{$ENDIF}

    procedure UndoSuspend;
    procedure UndoResume;
    procedure SpellCheck(AStartPos, ALength: Integer; ACheck: Boolean);

    function AddLine(S: String): Integer;
    procedure InsertLine(Index: Integer; S: String);
    procedure DeleteLine(Index: Integer);

    procedure InsertGraphic(AGraphic: TGraphic; const Sizeable: Boolean);
    procedure InsertLinkToFile(const FileName: String; Iconic: Boolean);
    procedure InsertObject(const OleClassName: String; Iconic: Boolean);
    procedure InsertObjectFromFile(const FileName: String; Iconic: Boolean);
    procedure InsertObjectFromInfo(const Info: TCreateInfo);

    property ActiveLineNo: DWORD read GetActiveLineNo;
    property DefaultConverter: TConversionClass
      read FDefaultConverter write FDefaultConverter;
    property DefAttributes: TTextAttributes read FDefAttributes write SetDefAttributes;
    property SelAttributes: TTextAttributes read FSelAttributes write SetSelAttributes;
    property PageRect: TRect read FPageRect write FPageRect;
    property Paragraph: TParaAttributes read FParagraph;

    property GutterAttributes: TGutterAttributes read FGutterAttributes write SetGutterAttributes;
    property LineLimitAttributes: TLineLimitAttributes read FLineLimitAttributes write SetLineLimitAttributes;
    property WordBreakType: TWordBreakType read FWordBreakType write SetWordBreakType;
    property UndoEnabled: Boolean read FUndoEnabled write SetUndoEnabled;

    property Gutters: TGutters read FGutters write SetGutters;
    property OldText: TCaption read FOldText;
    property OldLineCount: Integer read FOldLineCount;
    property OldSelStart: Integer read FOldSelStart;
    property OldSelLength: Integer read FOldSelLength;
    property CurLineCount: Integer read GetCurLineCount;

    property CanRedo: Boolean read GetCanRedo;
    property CanPaste: Boolean read GetCanPaste;
    property RedoName: TUndoName read GetRedoName;
    property UndoName: TUndoName read GetUndoName;
  end;

  TWMEditor = class(TWMCustomEditor)
  strict private
    class constructor Create;
    class destructor Destroy;
  published
    property Align;
    property Alignment;
    property Anchors;
    property BevelEdges;
    property BevelInner;
    property BevelOuter;
    property BevelKind default bkNone;
    property BevelWidth;
    property BiDiMode;
    property BorderStyle;
    property BorderWidth;
    property Color;
    property Ctl3D;
    property DragCursor;
    property DragKind;
    property DragMode;
    property Enabled;
    property Font;
    property HideSelection;
    property HideScrollBars;
    property ImeMode;
    property ImeName;
    property Constraints;
    property Lines;
    property MaxLength;
    property ParentBiDiMode;
    property ParentColor;
    property ParentCtl3D;
    property ParentFont;
    property ParentShowHint;
    property PlainText;
    property PopupMenu;
    property ReadOnly;
    property ScrollBars;
    property ShowHint;
    property TabOrder;
    property TabStop default True;
    property Touch;
    property Visible;
    property WantTabs;
    property WantReturns;
    property WordWrap;
    property StyleElements;
    property OnChange;
    property OnClick;
    property OnContextPopup;
    property OnDblClick;
    property OnDragDrop;
    property OnDragOver;
    property OnEndDock;
    property OnEndDrag;
    property OnEnter;
    property OnExit;
    property OnGesture;
    property OnKeyDown;
    property OnKeyPress;
    property OnKeyUp;
    property OnMouseActivate;
    property OnMouseDown;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseMove;
    property OnMouseUp;
    property OnMouseWheel;
    property OnMouseWheelDown;
    property OnMouseWheelUp;
    property OnProtectChange;
    property OnResizeRequest;
    property OnSaveClipboard;
    property OnSelectionChange;
    property OnStartDock;
    property OnStartDrag;

    property GutterAttributes;
    property LineLimitAttributes;
    property WordBreakType;
    property AllowInPlace;
    property AllowObjects;
    property Gutters;
  end;

  TWMEditorStyleHook = class(TScrollingStyleHook)
  strict private
    procedure EMSetBkgndColor(var Message: TMessage); message EM_SETBKGNDCOLOR;
    procedure EMSetCharFormat(var Message: TMessage); message EM_SETCHARFORMAT;
  strict protected
    procedure WndProc(var Message: TMessage); override;
  end;

implementation

{$WARN UNSUPPORTED_CONSTRUCT OFF}

uses
{$IFDEF CLR}
  System.Threading, System.Security, System.Security.Permissions, System.IO,
  WinUtils,
{$ELSE}
  Winapi.ActiveX,
{$ENDIF}
  Vcl.Printers, Vcl.Consts, System.RTLConsts, Vcl.ComStrs, Vcl.ActnList, Vcl.StdActns, System.Types,
  Winapi.UxTheme, Winapi.DwmApi, System.StrUtils, Winapi.CommDlg, Winapi.OleDlg;

const
  SectionSizeArea = 8;
  ShellDllName = 'shell32.dll';
  RTFConversionFormat: TConversionFormat = (
    ConversionClass: TConversion;
    Extension: 'rtf');
  TextConversionFormat: TConversionFormat = (
    ConversionClass: TConversion;
    Extension: 'txt');
  RichEditModuleName = 'RICHED20.DLL';

  CTwipsPerInch = 1440;
  CTwipsPerPoint = 20;
  CHundredthMMPerInch = 2540;
  CPointsPerInch = 72;

{$IFDEF CLR}
type
  THandleWrapper = class(TObject)
  private
    FShellModule: THandle;
    FRichEditModule: THandle;
    procedure UnloadModules;
  strict protected
    procedure Finalize; override;
  public
    destructor Destroy; override;
    procedure InitializeRichEd20;
    procedure InitializeShell32;
  end;
{$ENDIF}

type
  { OLE Extensions to the Rich Text Editor }
  { Converted from RICHOLE.H               }
  { Structure passed to GetObject and InsertObject }

  _ReObject = record
    cbStruct: DWORD; { Size of structure                }
    cp: ULONG; { Character position of object     }
    clsid: TCLSID; { Class ID of object               }
    poleobj: IOleObject; { OLE object interface             }
    pstg: IStorage; { Associated storage interface     }
    polesite: IOleClientSite; { Associated client site interface }
    sizel: TSize; { Size of object (may be 0,0)      }
    dvAspect: Longint; { Display aspect to use            }
    dwFlags: DWORD; { Object status flags              }
    dwUser: DWORD; { DWORD for user's use             }
  end;
  TReObject = _ReObject;

  {
   *  IRichEditOle
   *
   *  Purpose:
   *    Interface used by the client of RichEdit to perform OLE-related
   *    operations.
   *
   *    The methods herein may just want to be regular Windows messages.
  }

  IRichEditOle = interface(IUnknown)
    ['{00020d00-0000-0000-c000-000000000046}']
    function GetClientSite(out clientSite: IOleClientSite): HRESULT; stdcall;
    function GetObjectCount: HRESULT; stdcall;
    function GetLinkCount: HRESULT; stdcall;
    function GetObject(iob: Longint; out ReObject: TReObject;
      dwFlags: DWORD): HRESULT; stdcall;
    function InsertObject(var ReObject: TReObject): HRESULT; stdcall;
    function ConvertObject(iob: Longint; rclsidNew: TIID;
      lpstrUserTypeNew: LPCSTR): HRESULT; stdcall;
    function ActivateAs(rclsid: TIID; rclsidAs: TIID): HRESULT; stdcall;
    function SetHostNames(lpstrContainerApp: LPCSTR;
      lpstrContainerObj: LPCSTR): HRESULT; stdcall;
    function SetLinkAvailable(iob: Longint; fAvailable: BOOL): HRESULT; stdcall;
    function SetDvaspect(iob: Longint; dvAspect: DWORD): HRESULT; stdcall;
    function HandsOffStorage(iob: Longint): HRESULT; stdcall;
    function SaveCompleted(iob: Longint; const stg: IStorage): HRESULT; stdcall;
    function InPlaceDeactivate: HRESULT; stdcall;
    function ContextSensitiveHelp(fEnterMode: BOOL): HRESULT; stdcall;
    function GetClipboardData(var chrg: TCharRange; reco: DWORD;
      out dataObj: IDataObject): HRESULT; stdcall;
    function ImportDataObject(dataObj: IDataObject; cf: TClipFormat;
      hMetaPict: HGLOBAL): HRESULT; stdcall;
  end;

  {
   *  IRichEditOleCallback
   *
   *  Purpose:
   *    Interface used by the RichEdit to get OLE-related stuff from the
   *    application using RichEdit.
  }

  IRichEditOleCallback = interface(IUnknown)
    ['{00020d03-0000-0000-c000-000000000046}']
    function GetNewStorage(out stg: IStorage): HRESULT; stdcall;
    function GetInPlaceContext(out Frame: IOleInPlaceFrame;
      out Doc: IOleInPlaceUIWindow;
      lpFrameInfo: POleInPlaceFrameInfo): HRESULT; stdcall;
    function ShowContainerUI(fShow: BOOL): HRESULT; stdcall;
    function QueryInsertObject(const clsid: TCLSID; const stg: IStorage;
      cp: Longint): HRESULT; stdcall;
    function DeleteObject(const oleobj: IOleObject): HRESULT; stdcall;
    function QueryAcceptData(const dataObj: IDataObject;
      var cfFormat: TClipFormat; reco: DWORD; fReally: BOOL;
      hMetaPict: HGLOBAL): HRESULT; stdcall;
    function ContextSensitiveHelp(fEnterMode: BOOL): HRESULT; stdcall;
    function GetClipboardData(const chrg: TCharRange; reco: DWORD;
      out dataObj: IDataObject): HRESULT; stdcall;
    function GetDragDropEffect(fDrag: BOOL; grfKeyState: DWORD;
      var dwEffect: DWORD): HRESULT; stdcall;
    function GetContextMenu(seltype: Word; const oleobj: IOleObject;
      const chrg: TCharRange; out Menu: HMENU): HRESULT; stdcall;
  end;

  TRichEditOleCallback = class(TObject, IUnknown, IRichEditOleCallback)
  private
    FDocForm: IVCLFrameForm;
    FFrameForm: IVCLFrameForm;
    FAccelTable: HACCEL;
    FAccelCount: Integer;
    FAutoScroll: Boolean;
    procedure CreateAccelTable;
    procedure DestroyAccelTable;
    procedure AssignFrame;
  private
    FRefCount: Longint;
    FRichEdit: TWMCustomEditor;
  public
    constructor Create(ARichEdit: TWMCustomEditor);
    destructor Destroy; override;
    function QueryInterface(const iid: TGUID; out Obj): HRESULT; stdcall;
    function _AddRef: Longint; stdcall;
    function _Release: Longint; stdcall;
    function GetNewStorage(out stg: IStorage): HRESULT; stdcall;
    function GetInPlaceContext(out Frame: IOleInPlaceFrame;
      out Doc: IOleInPlaceUIWindow;
      lpFrameInfo: POleInPlaceFrameInfo): HRESULT; stdcall;
    function GetClipboardData(const chrg: TCharRange; reco: DWORD;
      out dataObj: IDataObject): HRESULT; stdcall;
    function GetContextMenu(seltype: Word; const oleobj: IOleObject;
      const chrg: TCharRange; out Menu: HMENU): HRESULT; stdcall;
    function ShowContainerUI(fShow: BOOL): HRESULT; stdcall;
    function QueryInsertObject(const clsid: TCLSID; const stg: IStorage;
      cp: Longint): HRESULT; stdcall;
    function DeleteObject(const oleobj: IOleObject): HRESULT; stdcall;
    function QueryAcceptData(const dataObj: IDataObject; var cfFormat: TClipFormat;
      reco: DWORD; fReally: BOOL; hMetaPict: HGLOBAL): HRESULT; stdcall;
    function ContextSensitiveHelp(fEnterMode: BOOL): HRESULT; stdcall;
    function GetDragDropEffect(fDrag: BOOL; grfKeyState: DWORD;
      var dwEffect: DWORD): HRESULT; stdcall;
  end;

  TImageDataObject = class(TInterfacedObject, IDataObject)
  private
    FGraphic: TGraphic;
  public
    constructor Create(AGraphic: TGraphic); virtual;
    { IDataObject }
    function GetData(const FormatEtcIn: TFormatEtc; out Medium: TStgMedium):
      HRESULT; stdcall;
    function GetDataHere(const FormatEtc: TFormatEtc; out Medium: TStgMedium):
      HRESULT; stdcall;
    function QueryGetData(const FormatEtc: TFormatEtc): HRESULT;
      stdcall;
    function GetCanonicalFormatEtc(const FormatEtc: TFormatEtc;
      out FormatEtcOut: TFormatEtc): HRESULT; stdcall;
    function SetData(const FormatEtc: TFormatEtc; var Medium: TStgMedium;
      fRelease: BOOL): HRESULT; stdcall;
    function EnumFormatEtc(dwDirection: Longint; out EnumFormatEtc:
      IEnumFormatEtc): HRESULT; stdcall;
    function DAdvise(const FormatEtc: TFormatEtc; advf: Longint;
      const advSink: IAdviseSink; out dwConnection: Longint): HRESULT; stdcall;
    function DUnadvise(dwConnection: Longint): HRESULT; stdcall;
    function EnumDAdvise(out enumAdvise: IEnumStatData): HRESULT;
      stdcall;
  end;

var
  ComCtlVersion: Integer;
  ConversionFormatList: TList;
{$IFDEF CLR}
  HandleWrapper: THandleWrapper;
{$ELSE}
  ShellModule: THandle;
  FRichEditModule: THandle;
{$ENDIF}
  WBType: TWordBreakType;

{ OLE utility routines }

function WStrLen(Str: PWideChar): Integer;
begin
  Result := 0;
  while Str[Result] <> #0 do
    Inc(Result);
end;

procedure ReleaseObject(var Obj);
begin
  if IUnknown(Obj) <> nil then
  begin
    IUnknown(Obj) := nil;
  end;
end;

procedure CreateStorage(var Storage: IStorage);
var
  LockBytes: ILockBytes;
begin
  OleCheck(CreateILockBytesOnHGlobal(0, True, LockBytes));
  try
    OleCheck(StgCreateDocfileOnILockBytes(LockBytes,
      STGM_READWRITE or STGM_SHARE_EXCLUSIVE or STGM_CREATE, 0, Storage));
  finally
    ReleaseObject(LockBytes);
  end;
end;

procedure DestroyMetaPict(MetaPict: HGLOBAL);
begin
  if MetaPict <> 0 then
  begin
    DeleteMetaFile(PMetafilePict(GlobalLock(MetaPict))^.hMF);
    GlobalUnlock(MetaPict);
    GlobalFree(MetaPict);
  end;
end;

function OleSetDrawAspect(OleObject: IOleObject; Iconic: Boolean;
  IconMetaPict: HGLOBAL; var DrawAspect: Longint): HRESULT;
var
  OleCache: IOleCache;
  EnumStatData: IEnumStatData;
  OldAspect, AdviseFlags, Connection: Longint;
  TempMetaPict: HGLOBAL;
  FormatEtc: TFormatEtc;
  Medium: TStgMedium;
  ClassID: TCLSID;
  StatData: TStatData;
begin
  Result := S_OK;
  OldAspect := DrawAspect;
  if Iconic then
  begin
    DrawAspect := DVASPECT_ICON;
    AdviseFlags := ADVF_NODATA;
  end
  else
  begin
    DrawAspect := DVASPECT_CONTENT;
    AdviseFlags := ADVF_PRIMEFIRST;
  end;
  if (DrawAspect <> OldAspect) or (DrawAspect = DVASPECT_ICON) then
  begin
    Result := OleObject.QueryInterface(IOleCache, OleCache);
    if Succeeded(Result) then
    try
      if DrawAspect <> OldAspect then
      begin
        { Setup new cache with the new aspect }
        FillChar(FormatEtc, SizeOf(FormatEtc), 0);
        FormatEtc.dwAspect := DrawAspect;
        FormatEtc.lindex := -1;
        Result := OleCache.Cache(FormatEtc, AdviseFlags, Connection);
      end;
      if Succeeded(Result) and (DrawAspect = DVASPECT_ICON) then
      begin
        TempMetaPict := 0;
        if IconMetaPict = 0 then
        begin
          if Succeeded(OleObject.GetUserClassID(ClassID)) then
          begin
            TempMetaPict := OleGetIconOfClass(ClassID, nil, True);
            IconMetaPict := TempMetaPict;
          end;
        end;
        try
          FormatEtc.cfFormat := CF_METAFILEPICT;
          FormatEtc.ptd := nil;
          FormatEtc.dwAspect := DVASPECT_ICON;
          FormatEtc.lindex := -1;
          FormatEtc.tymed := TYMED_MFPICT;
          Medium.tymed := TYMED_MFPICT;
          Medium.hMetaFilePict := IconMetaPict;
          Medium.unkForRelease := nil;
          Result := OleCache.SetData(FormatEtc, Medium, False);
        finally
          DestroyMetaPict(TempMetaPict);
        end;
      end;
      if Succeeded(Result) and (DrawAspect <> OldAspect) then
      begin
        { remove any existing caches that are set up for the old display aspect }
        OleCache.EnumCache(EnumStatData);
        if EnumStatData <> nil then
        try
          while EnumStatData.Next(1, StatData, nil) = 0 do
            if StatData.FormatEtc.dwAspect = OldAspect then
              OleCache.Uncache(StatData.dwConnection);
        finally
          ReleaseObject(EnumStatData);
        end;
      end;
    finally
      ReleaseObject(OleCache);
    end;
    if Succeeded(Result) and (DrawAspect <> DVASPECT_ICON) then
      OleObject.Update;
  end;
end;

function GetIconMetaPict(OleObject: IOleObject; DrawAspect: Longint): HGLOBAL;
var
  DataObject: IDataObject;
  FormatEtc: TFormatEtc;
  Medium: TStgMedium;
  ClassID: TCLSID;
begin
  Result := 0;
  if DrawAspect = DVASPECT_ICON then
  begin
    OleObject.QueryInterface(IDataObject, DataObject);
    if DataObject <> nil then
    begin
      FormatEtc.cfFormat := CF_METAFILEPICT;
      FormatEtc.ptd := nil;
      FormatEtc.dwAspect := DVASPECT_ICON;
      FormatEtc.lindex := -1;
      FormatEtc.tymed := TYMED_MFPICT;
      if Succeeded(DataObject.GetData(FormatEtc, Medium)) then
        Result := Medium.hMetaFilePict;
      ReleaseObject(DataObject);
    end;
  end;
  if Result = 0 then
  begin
    OleCheck(OleObject.GetUserClassID(ClassID));
    Result := OleGetIconOfClass(ClassID, nil, True);
  end;
end;

// VCL

function GetVCLFrameForm(Form: TCustomForm): IVCLFrameForm;
begin
  if Form.OleFormObject = nil then
    TOleForm.Create(Form);
  Result := Form.OleFormObject as IVCLFrameForm;
end;

function IsFormMDIChild(Form: TCustomForm): Boolean;
begin
  Result := (Form is TForm) and (TForm(Form).FormStyle = fsMDIChild);
end;

{ TTextAttributes }

constructor TTextAttributes.Create(AOwner: TWMCustomEditor;
  AttributeType: TAttributeType);
begin
  inherited Create;
  FEditor := AOwner;
  FType := AttributeType;
end;

procedure TTextAttributes.InitFormat(var Format: TCharFormat2);
begin
{$IFDEF CLR}
  Format.cbSize := Marshal.SizeOf(TypeOf(TCharFormat2));
{$ELSE}
  FillChar(Format, SizeOf(TCharFormat2), 0);
  Format.cbSize := SizeOf(TCharFormat2);
{$ENDIF}
end;

function TTextAttributes.GetConsistentAttributes: TConsistentAttributes;
var
  Format: TCharFormat2;
begin
  Result := [];
  if FEditor.HandleAllocated and (FType = atSelected) then
  begin
    InitFormat(Format);
    SendGetStructMessage(FEditor.Handle, EM_GETCHARFORMAT,
      WPARAM(FType = atSelected), Format, True);
    with Format do
    begin
      if (dwMask and CFM_BOLD) <> 0 then Include(Result, caBold);
      if (dwMask and CFM_COLOR) <> 0 then Include(Result, caColor);
      if (dwMask and CFM_FACE) <> 0 then Include(Result, caFace);
      if (dwMask and CFM_ITALIC) <> 0 then Include(Result, caItalic);
      if (dwMask and CFM_SIZE) <> 0 then Include(Result, caSize);
      if (dwMask and CFM_STRIKEOUT) <> 0 then Include(Result, caStrikeOut);
      if (dwMask and CFM_UNDERLINE) <> 0 then Include(Result, caUnderline);
      if (dwMask and CFM_PROTECTED) <> 0 then Include(Result, caProtected);
    end;
  end;
end;

procedure TTextAttributes.GetAttributes(var Format: TCharFormat2);
begin
  InitFormat(Format);
  if FEditor.HandleAllocated then
    SendGetStructMessage(FEditor.Handle, EM_GETCHARFORMAT,
      WPARAM(FType = atSelected), Format, True);
end;

procedure TTextAttributes.SetAttributes(var Format: TCharFormat2);
var
  Flag: Longint;
begin
  if FType = atSelected then Flag := SCF_SELECTION
  else Flag := 0;
  if FEditor.HandleAllocated then
    SendStructMessage(FEditor.Handle, EM_SETCHARFORMAT, Flag, Format);
end;

function TTextAttributes.GetCharset: TFontCharset;
var
  Format: TCharFormat2;
begin
  GetAttributes(Format);
  Result := Format.bCharset;
end;

procedure TTextAttributes.SetCharset(Value: TFontCharset);
var
  Format: TCharFormat2;
begin
  InitFormat(Format);
  with Format do
  begin
    dwMask := CFM_CHARSET;
    bCharSet := Value;
  end;
  SetAttributes(Format);
end;

function TTextAttributes.GetProtected: Boolean;
var
  Format: TCharFormat2;
begin
  GetAttributes(Format);
  with Format do
    if (dwEffects and CFE_PROTECTED) <> 0 then
      Result := True else
      Result := False;
end;

procedure TTextAttributes.SetProtected(Value: Boolean);
var
  Format: TCharFormat2;
begin
  InitFormat(Format);
  with Format do
  begin
    dwMask := CFM_PROTECTED;
    if Value then dwEffects := CFE_PROTECTED;
  end;
  SetAttributes(Format);
end;

function TTextAttributes.GetColor: TColor;
var
  Format: TCharFormat2;
begin
  GetAttributes(Format);
  with Format do
    if (dwEffects and CFE_AUTOCOLOR) <> 0 then
      Result := clWindowText else
      Result := crTextColor;
end;

procedure TTextAttributes.SetColor(Value: TColor);
var
  Format: TCharFormat2;
begin
  InitFormat(Format);
  with Format do
  begin
    dwMask := CFM_COLOR;
    if Value = clWindowText then
      dwEffects := CFE_AUTOCOLOR else
      crTextColor := ColorToRGB(Value);
  end;
  SetAttributes(Format);
end;

function TTextAttributes.GetName: TFontName;
var
  Format: TCharFormat2;
begin
  GetAttributes(Format);
  Result := Format.szFaceName;
end;

procedure TTextAttributes.SetName(Value: TFontName);
var
  Format: TCharFormat2;
begin
  InitFormat(Format);
  with Format do
  begin
    dwMask := CFM_FACE;
{$IFDEF CLR}
    szFaceName := Value;
{$ELSE}
    StrPLCopy(szFaceName, Value, Length(szFaceName) - 1);
{$ENDIF}
  end;
  SetAttributes(Format);
end;

function TTextAttributes.GetStyle: TFontStyles;
var
  Format: TCharFormat2;
begin
  Result := [];
  GetAttributes(Format);
  with Format do
  begin
    if (dwEffects and CFE_BOLD) <> 0 then Include(Result, fsBold);
    if (dwEffects and CFE_ITALIC) <> 0 then Include(Result, fsItalic);
    if (dwEffects and CFE_UNDERLINE) <> 0 then Include(Result, fsUnderline);
    if (dwEffects and CFE_STRIKEOUT) <> 0 then Include(Result, fsStrikeOut);
  end;
end;

function TTextAttributes.GetUnderLineStyle: Byte;
var
  Format: TCharFormat2;
begin
  Result := 0;
  GetAttributes(Format);
  with Format do
  begin
    if (dwEffects and CFE_UNDERLINE) <> 0 then Result := bUnderlineType;
  end;
end;

procedure TTextAttributes.SetStyle(Value: TFontStyles);
var
  Format: TCharFormat2;
begin
  InitFormat(Format);
  with Format do
  begin
    dwMask := CFM_BOLD or CFM_ITALIC or CFM_UNDERLINE or CFM_STRIKEOUT;
    if fsBold in Value then dwEffects := dwEffects or CFE_BOLD;
    if fsItalic in Value then dwEffects := dwEffects or CFE_ITALIC;
    if fsUnderline in Value then dwEffects := dwEffects or CFE_UNDERLINE;
    if fsStrikeOut in Value then dwEffects := dwEffects or CFE_STRIKEOUT;
  end;
  SetAttributes(Format);
end;

procedure TTextAttributes.SetUnderLineStyle(Value: Byte);
var
  Format: TCharFormat2;
begin
  InitFormat(Format);
  with Format do
  begin
    dwMask         := CFM_UNDERLINE or CFM_UNDERLINETYPE;
    dwEffects      := CFE_UNDERLINE;
    bUnderlineType := Value;
  end;
  SetAttributes(Format);
end;

function TTextAttributes.GetSize: Integer;
var
  Format: TCharFormat2;
begin
  GetAttributes(Format);
  Result := Format.yHeight div 20;
end;

procedure TTextAttributes.SetSize(Value: Integer);
var
  Format: TCharFormat2;
begin
  InitFormat(Format);
  with Format do
  begin
    dwMask := DWORD(CFM_SIZE);
    yHeight := Value * 20;
  end;
  SetAttributes(Format);
end;

function TTextAttributes.GetHeight: Integer;
begin
  Result := MulDiv(Size, FEditor.FScreenLogPixels, 72);
end;

procedure TTextAttributes.SetHeight(Value: Integer);
begin
  Size := MulDiv(Value, 72, FEditor.FScreenLogPixels);
end;

function TTextAttributes.GetPitch: TFontPitch;
var
  Format: TCharFormat2;
begin
  GetAttributes(Format);
  case (Format.bPitchAndFamily and $03) of
    DEFAULT_PITCH: Result := fpDefault;
    VARIABLE_PITCH: Result := fpVariable;
    FIXED_PITCH: Result := fpFixed;
  else
    Result := fpDefault;
  end;
end;

procedure TTextAttributes.SetPitch(Value: TFontPitch);
var
  Format: TCharFormat2;
begin
  InitFormat(Format);
  with Format do
  begin
    case Value of
      fpVariable: Format.bPitchAndFamily := VARIABLE_PITCH;
      fpFixed: Format.bPitchAndFamily := FIXED_PITCH;
    else
      Format.bPitchAndFamily := DEFAULT_PITCH;
    end;
  end;
  SetAttributes(Format);
end;

procedure TTextAttributes.Assign(Source: TPersistent);
begin
  if Source is TFont then
  begin
    Color := TFont(Source).Color;
    Name := TFont(Source).Name;
    Charset := TFont(Source).Charset;
    Style := TFont(Source).Style;
    Size := TFont(Source).Size;
    Pitch := TFont(Source).Pitch;
  end
  else if Source is TTextAttributes then
  begin
    Color := TTextAttributes(Source).Color;
    Name := TTextAttributes(Source).Name;
    Charset := TTextAttributes(Source).Charset;
    Style := TTextAttributes(Source).Style;
    Pitch := TTextAttributes(Source).Pitch;
    Size := TTextAttributes(Source).Size;
  end
  else inherited Assign(Source);
end;

procedure TTextAttributes.AssignTo(Dest: TPersistent);
begin
  if Dest is TFont then
  begin
    TFont(Dest).Color := Color;
    TFont(Dest).Name := Name;
    TFont(Dest).Charset := Charset;
    TFont(Dest).Style := Style;
    TFont(Dest).Size := Size;
    TFont(Dest).Pitch := Pitch;
  end
  else if Dest is TTextAttributes then
  begin
    TTextAttributes(Dest).Color := Color;
    TTextAttributes(Dest).Name := Name;
    TTextAttributes(Dest).Charset := Charset;
    TTextAttributes(Dest).Style := Style;
    TTextAttributes(Dest).Pitch := Pitch;
  end
  else inherited AssignTo(Dest);
end;

{ TParaAttributes }

constructor TParaAttributes.Create(AOwner: TWMCustomEditor);
begin
  inherited Create;
  FEditor := AOwner;
end;

procedure TParaAttributes.InitPara(var Paragraph: TParaFormat2);
begin
{$IFDEF CLR}
  Paragraph.cbSize := Marshal.SizeOf(TypeOf(TParaFormat2));
{$ELSE}
  FillChar(Paragraph, SizeOf(TParaFormat2), 0);
  Paragraph.cbSize := SizeOf(TParaFormat2);
//  FillChar(Paragraph, SizeOf(TParaFormat), 0);
//  Paragraph.cbSize := SizeOf(TParaFormat);
{$ENDIF}
end;

procedure TParaAttributes.GetAttributes(var Paragraph: TParaFormat2);
begin
  InitPara(Paragraph);
  if FEditor.HandleAllocated then
    SendGetStructMessage(FEditor.Handle, EM_GETPARAFORMAT, 0, Paragraph, True);
end;

procedure TParaAttributes.SetAttributes(var Paragraph: TParaFormat2);
begin
  FEditor.HandleNeeded; { we REALLY need the handle for BiDi }
  if FEditor.HandleAllocated then
  begin
    if FEditor.UseRightToLeftAlignment then
      if Paragraph.wAlignment = PFA_LEFT then
        Paragraph.wAlignment := PFA_RIGHT
      else if Paragraph.wAlignment = PFA_RIGHT then
        Paragraph.wAlignment := PFA_LEFT;
    SendStructMessage(FEditor.Handle, EM_SETPARAFORMAT, 0, Paragraph);
  end;
end;

function TParaAttributes.GetAlignment: TAlignment;
var
  Paragraph: TParaFormat2;
begin
  GetAttributes(Paragraph);
  Result := TAlignment(Paragraph.wAlignment - 1);
end;

procedure TParaAttributes.SetAlignment(Value: TAlignment);
var
  Paragraph: TParaFormat2;
begin
  InitPara(Paragraph);
  with Paragraph do
  begin
    dwMask := PFM_ALIGNMENT;
    wAlignment := Ord(Value) + 1;
  end;
  SetAttributes(Paragraph);
end;

function TParaAttributes.GetNumbering: TNumberingStyle;
var
  Paragraph: TParaFormat2;
begin
  GetAttributes(Paragraph);
  Result := TNumberingStyle(Paragraph.wNumbering);
end;

procedure TParaAttributes.SetNumbering(Value: TNumberingStyle);
var
  Paragraph: TParaFormat2;
begin
  case Value of
    nsBullet: if LeftIndent < 10 then LeftIndent := 10;
    nsNone: LeftIndent := 0;
  end;
  InitPara(Paragraph);
  with Paragraph do
  begin
    dwMask := PFM_NUMBERING;
    wNumbering := Ord(Value);
  end;
  SetAttributes(Paragraph);
end;

function TParaAttributes.GetFirstIndent: Longint;
var
  Paragraph: TParaFormat2;
begin
  GetAttributes(Paragraph);
  Result := Paragraph.dxStartIndent div 20
end;

procedure TParaAttributes.SetFirstIndent(Value: Longint);
var
  Paragraph: TParaFormat2;
begin
  InitPara(Paragraph);
  with Paragraph do
  begin
    dwMask := PFM_STARTINDENT;
    dxStartIndent := Value * 20;
  end;
  SetAttributes(Paragraph);
end;

function TParaAttributes.GetLeftIndent: Longint;
var
  Paragraph: TParaFormat2;
begin
  GetAttributes(Paragraph);
  Result := Paragraph.dxOffset div 20;
end;

procedure TParaAttributes.SetLeftIndent(Value: Longint);
var
  Paragraph: TParaFormat2;
begin
  InitPara(Paragraph);
  with Paragraph do
  begin
    dwMask := PFM_OFFSET;
    dxOffset := Value * 20;
  end;
  SetAttributes(Paragraph);
end;

function TParaAttributes.GetRightIndent: Longint;
var
  Paragraph: TParaFormat2;
begin
  GetAttributes(Paragraph);
  Result := Paragraph.dxRightIndent div 20;
end;

procedure TParaAttributes.SetRightIndent(Value: Longint);
var
  Paragraph: TParaFormat2;
begin
  InitPara(Paragraph);
  with Paragraph do
  begin
    dwMask := PFM_RIGHTINDENT;
    dxRightIndent := Value * 20;
  end;
  SetAttributes(Paragraph);
end;

function TParaAttributes.GetTab(Index: Byte): Longint;
var
  Paragraph: TParaFormat2;
begin
  GetAttributes(Paragraph);
  Result := Paragraph.rgxTabs[Index] div 20;
end;

procedure TParaAttributes.SetTab(Index: Byte; Value: Longint);
var
  Paragraph: TParaFormat2;
begin
  GetAttributes(Paragraph);
  with Paragraph do
  begin
    rgxTabs[Index] := Value * 20;
    dwMask := PFM_TABSTOPS;
    if cTabCount < Index then cTabCount := Index;
    SetAttributes(Paragraph);
  end;
end;

function TParaAttributes.GetTabCount: Integer;
var
  Paragraph: TParaFormat2;
begin
  GetAttributes(Paragraph);
  Result := Paragraph.cTabCount;
end;

function TParaAttributes.GetLineSpacing: Longint;
var
  Paragraph: TParaFormat2;
begin
  GetAttributes(Paragraph);
  Result := Paragraph.dyLineSpacing div CTwipsPerPoint;
end;

function TParaAttributes.GetLineSpacingRule: TLineSpacingRule;
var
  Paragraph: TParaFormat2;
begin
  GetAttributes(Paragraph);
  Result := TLineSpacingRule(Paragraph.bLineSpacingRule);
end;

procedure TParaAttributes.SetTabCount(Value: Integer);
var
  Paragraph: TParaFormat2;
begin
  GetAttributes(Paragraph);
  with Paragraph do
  begin
    dwMask := PFM_TABSTOPS;
    cTabCount := Value;
    SetAttributes(Paragraph);
  end;
end;

procedure TParaAttributes.SetLineSpacing(Value: Longint);
var
  Paragraph: TParaFormat2;
begin
  GetAttributes(Paragraph);
  with Paragraph do
  begin
    dwMask := PFM_LINESPACING;
    dyLineSpacing := Value * CTwipsPerPoint;
  end;
  SetAttributes(Paragraph);
end;

procedure TParaAttributes.SetLineSpacingRule(Value: TLineSpacingRule);
var
  Paragraph: TParaFormat2;
begin
  GetAttributes(Paragraph);
  with Paragraph do
  begin
    dwMask := PFM_LINESPACING;
    bLineSpacingRule := Ord(Value);
  end;
  SetAttributes(Paragraph);
end;

procedure TParaAttributes.Assign(Source: TPersistent);
var
  I: Integer;
begin
  if Source is TParaAttributes then
  begin
    Alignment := TParaAttributes(Source).Alignment;
    FirstIndent := TParaAttributes(Source).FirstIndent;
    LeftIndent := TParaAttributes(Source).LeftIndent;
    RightIndent := TParaAttributes(Source).RightIndent;
    Numbering := TParaAttributes(Source).Numbering;
    for I := 0 to MAX_TAB_STOPS - 1 do
      Tab[I] := TParaAttributes(Source).Tab[I];
  end
  else inherited Assign(Source);
end;

{ TGutterAttributes }

constructor TGutterAttributes.Create(AOwner: TWMCustomEditor);
begin
  inherited Create;
  FEditor := AOwner;

  FColor           := clBtnFace;
  FDivisionColor   := clGray;
  FDivisionVisible := False;
  FWidth           := 0;
  FVisible         := False;

  FFont := TFont.Create;
  FFont.Assign(FEditor.Font);
end;

destructor TGutterAttributes.Destroy;
begin
  FFont.Free;
  inherited;
end;

procedure TGutterAttributes.SetColor(Value: TColor);
begin
  if FColor <> Value then
  begin
    FColor := Value;
    FEditor.Invalidate;
  end;
end;

procedure TGutterAttributes.SetDivisionColor(Value: TColor);
begin
  if FDivisionColor <> Value then
  begin
    FDivisionColor := Value;
    FEditor.Invalidate;
  end;
end;

procedure TGutterAttributes.SetDivisionVisible(Value: Boolean);
begin
  if FDivisionVisible <> Value then
  begin
    FDivisionVisible := Value;
    FEditor.Invalidate;
  end;
end;

procedure TGutterAttributes.SetFont(Value: TFont);
begin
  FFont.Assign(Value);
  FEditor.Gutters.Changed;
end;

procedure TGutterAttributes.SetWidth(Value: Integer);
begin
  if FWidth <> Value then
  begin
    FWidth := Value;
    ApplyChanged(FVisible);
//    FEditor.RecreateWnd;
  end;
end;

procedure TGutterAttributes.SetVisible(Value: Boolean);
begin
  if FVisible <> Value then
  begin
    FVisible := Value;
    ApplyChanged(FVisible);
//    FEditor.Invalidate;
  end;
end;

procedure TGutterAttributes.ApplyChanged(Active: Boolean);
begin
  FEditor.HandleNeeded; { we REALLY need the handle for BiDi }
  if FEditor.HandleAllocated then
  begin
    if Active then
    begin
//      ShowMessage('1');
      SendMessage(FEditor.Handle, EM_SETMARGINS, EC_LEFTMARGIN, MakeLong(Width, 0));
    end
    else
      SendMessage(FEditor.Handle, EM_SETMARGINS, EC_LEFTMARGIN, MakeLong(0, 0));
  end
  else FEditor.RecreateWnd;
end;

procedure TGutterAttributes.Assign(Source: TPersistent);
var
  I: Integer;
begin
  if Source is TGutterAttributes then
  begin
    Color := TGutterAttributes(Source).Color;
    DivisionColor := TGutterAttributes(Source).DivisionColor;
    DivisionVisible := TGutterAttributes(Source).DivisionVisible;
    Width := TGutterAttributes(Source).Width;
    Visible := TGutterAttributes(Source).Visible;
  end
  else inherited Assign(Source);
end;

{ TGutter }

constructor TGutter.Create(ACollection: TCollection);
begin
  inherited Create(ACollection);

  FID      := 0;
  FCharPos := 0;
  FLineNo  := -1;
  FLines   := TStringList.Create;

  FSelected  := False;

  FUndoStack := TStack.Create;
  FRedoStack := TStack.Create;
end;

destructor TGutter.Destroy;
begin
  while FUndoStack.Count > 0 do
    Dispose(FUndoStack.Pop);
  FUndoStack.Free;

  while FUndoStack.Count > 0 do
    Dispose(FUndoStack.Pop);
  FRedoStack.Free;

  FLines.Free;
  inherited Destroy;
end;

procedure TGutter.Assign(Source: TPersistent);
begin
  if Source is TGutter then
  begin
    if Assigned(Collection) then Collection.BeginUpdate;
    try
//      FCharPos      := TGutter(Source).CharPos;
      FCaption      := TGutter(Source).Caption;
      FLineNo       := TGutter(Source).LineNo;
      FLines.Assign(TGutter(Source).Lines);
      FSelected     := TGutter(Source).Selected;
      FUndoStack  := TGutter(Source).FUndoStack;
      FRedoStack  := TGutter(Source).FRedoStack;
    finally
      if Assigned(Collection) then Collection.EndUpdate;
    end;
  end
  else
    inherited Assign(Source);
end;

{function TGutter.GetDisplayRect: TRect;
var
  Comp: TComposition;
  GroupRect: TRect;
begin
  Comp := Composition;
  if Comp <> nil then
  begin
    Result := Comp.ClientRect;
    Result.TopLeft := Comp.ClientToScreen(Result.TopLeft);
    Result.BottomRight := Comp.ClientToScreen(Result.BottomRight);

    Result.TopLeft := Comp.TimeLine.ScreenToClient(Result.TopLeft);
    Result.BottomRight := Comp.TimeLine.ScreenToClient(Result.BottomRight);

    GroupRect := Comp.Group.DisplayRect;
    if Result.Top < GroupRect.Top then Result.Top := GroupRect.Top - 1;
    if Result.Bottom > GroupRect.Bottom + 1 then Result.Bottom := GroupRect.Bottom + 1;

    Result.Left  := Comp.TimeLine.GetXPosFromFrameNumber(InPoint);
    Result.Right := Comp.TimeLine.GetXPosFromFrameNumber(OutPoint);
  end
  else
  begin
    with TimeLine do
    begin
      if TrackType = ttVideo then
      begin
        Comp := VideoCompositions[VideoCount - 1];
        Result := Comp.DisplayRect;

        Result.Top    := Result.Top - (DragTargetIndex - VideoCount + 1) * 19 + (DragTargetIndex - VideoCount + 1);
        Result.Bottom := Result.Top + 19;
      end
      else if TrackType = ttAudio then
      begin
        Comp := AudioCompositions[AudioCount - 1];
        Result := Comp.DisplayRect;

        Result.Top    := Result.Bottom + (DragTargetIndex - AudioCount) * 19 - (DragTargetIndex - AudioCount) - 1;
        Result.Bottom := Result.Top + 19;
      end;

      GroupRect := Comp.Group.DisplayRect;
      if Result.Top < GroupRect.Top then Result.Top := GroupRect.Top - 1;
      if Result.Bottom > GroupRect.Bottom + 1 then Result.Bottom := GroupRect.Bottom + 1;

      Result.Left  := Comp.TimeLine.GetXPosFromFrameNumber(InPoint);
      Result.Right := Comp.TimeLine.GetXPosFromFrameNumber(OutPoint);
    end;
  end;

{  if Comp = nil then Comp := DragSourceComp;
  if Comp = nil then exit;

  Result := Comp.ClientRect;
  Result.TopLeft := Comp.ClientToScreen(Result.TopLeft);
  Result.BottomRight := Comp.ClientToScreen(Result.BottomRight);

  Result.TopLeft := Comp.TimeLine.ScreenToClient(Result.TopLeft);
  Result.BottomRight := Comp.TimeLine.ScreenToClient(Result.BottomRight);

  GroupRect := Comp.Group.DisplayRect;
  if Result.Top < GroupRect.Top then Result.Top := GroupRect.Top - 1;
  if Result.Bottom > GroupRect.Bottom + 1 then Result.Bottom := GroupRect.Bottom + 1;

  Result.Left  := Comp.TimeLine.GetXPosFromFrameNumber(InPoint);
  Result.Right := Comp.TimeLine.GetXPosFromFrameNumber(OutPoint); }

//  if Result.Left = Result.Right then Result.Right := Result.Right + 1;
{end; }

procedure TGutter.SetID(Value: Integer);
begin
  if (FID <> Value) then
  begin
    FID := Value;
    Changed(False);
  end;
end;

procedure TGutter.SetCaption(Value: String);
begin
  if (FCaption <> Value) then
  begin
    FCaption := Value;
    Changed(False);
  end;
end;

{procedure TGutter.SetCharPos(Value: Integer);
begin
  if (FCharPos <> Value) then
  begin
    FCharPos := Value;
    Changed(False);
  end;
end; }

procedure TGutter.SetLineNo(Value: Integer);
var
  P: PInteger;
begin
  if FLineNo <> Value then
  begin
    if not (csDesigning in GetEditor.ComponentState) then
    begin
      P := New(PInteger);
      P^ := FLineNo;
      FUndoStack.Push(P);
    end;

    FLineNo  := Value;
//    if FLineNo < SendMessage(GetEditor.Handle, EM_GETLINECOUNT, 0, 0) then
      FCharPos := SendMessage(GetEditor.Handle, EM_LINEINDEX, FLineNo, 0);
//    else FCharPos := -1;

    TGutters(Collection).Sort;

    Changed(False);
  end;
end;

procedure TGutter.SetLines(Value: TStrings);
begin
  FLines.Assign(Value);
  Changed(False);
end;

procedure TGutter.SetSelected(Value: Boolean);
begin
  if FSelected <> Value then
  begin
    FSelected := Value;
    Changed(False);
  end;
end;

function TGutter.GetEditor: TWMCustomEditor;
begin
  if Assigned(Collection) and (Collection is TGutters) then
    Result := TGutters(Collection).Editor
  else
    Result := nil;
end;

procedure TGutter.SetIndex(Value: Integer);
begin
  inherited SetIndex(Value);
end;

type
  // Helper class to allow sorting of a TCollection
  {$HINTS OFF}
  TShadowedCollection = class(TPersistent)
  private
    FItemClass: TCollectionItemClass;
    FItems: TList;
  end;
  {$HINTS ON}

{ TGutters }

constructor TGutters.Create(AEditor: TWMCustomEditor; AGutterClass: TGutterClass);
begin
  inherited Create(AGutterClass);
  FEditor := AEditor;
end;

function TGutters.Add: TGutter;
begin
  Result := TGutter(inherited Add);
end;

{function TGutters.Add(AMediaProperty: TMediaProperty): TTrack;
begin
  Result := TTrack(inherited Add);
  Result.DragSourceComp   := Composition;
  Result.DragTargetComp   := Composition;
  if Composition <> nil then
  begin
    Result.DragTargetIndex  := Composition.Index;
    if Composition is TVideoComposition then Result.TrackType := ttVideo
    else if Composition is TAudioComposition then Result.TrackType := ttAudio;

    Composition.CalcTrackPoint;
  end
  else Result.DragTargetIndex  := -1;

  Result.MediaProperty := AMediaProperty;
end; }

procedure TGutters.Delete(Index: Integer);
begin
{  with Editor do
    if FSelectedTrackList.IndexOf(Items[Index]) >= 0 then
      FSelectedTrackList.Remove(Items[Index]); }

  inherited Delete(Index);
end;

procedure TGutters.Undo(Index: Integer);
var
  I: Integer;
  P: PInteger;
begin
  if (Index < 0) or (Index > Count - 1) then exit;

  for I := Index to Count - 1 do
  begin
    if Items[I].FUndoStack.Count > 0 then
    begin
      P := New(PInteger);
      P^ := Items[I].FLineNo;
      Items[I].FRedoStack.Push(P);

      P := Items[I].FUndoStack.Pop;
      if P^ >= 0 then
        Items[I].FLineNo := P^;

      Dispose(P);
    end;
  end;
  Changed;
end;

procedure TGutters.Redo(Index: Integer);
var
  I: Integer;
  P: PInteger;
begin
  if (Index < 0) or (Index > Count - 1) then exit;

  for I := Index to Count - 1 do
  begin
    if Items[I].FRedoStack.Count > 0 then
    begin
      P := New(PInteger);
      P^ := Items[I].FLineNo;
      Items[I].FUndoStack.Push(P);

      P := Items[I].FRedoStack.Pop;
      if P^ >= 0 then
        Items[I].FLineNo := P^;

      Dispose(P);
    end;
  end;
  Changed;
end;

function TGutters.GetGutter(Index: Integer): TGutter;
begin
  Result := TGutter(inherited Items[Index]);
end;

procedure TGutters.SetGutter(Index: Integer; Value: TGutter);
begin
  Items[Index].Assign(Value);
end;

function TGutters.GetOwner: TPersistent;
begin
  Result := FEditor;
end;

procedure TGutters.Update(Item: TCollectionItem);
begin
  inherited Update(Item);
  if Item <> nil then Editor.Invalidate;
end;

function TGutters.Compare(Item1, Item2: TGutter): Integer;
begin
(*
Descendant classes would override this method and cast Item1
and Item2 to the
decendant class's collection item type perform the field
comparisions
*)
  if Item1.LineNo < Item2.LineNo then
    Result := -1
  else if Item1.LineNo > Item2.LineNo then
    Result := 1
  else Result := 0;
end;

procedure TGutters.QuickSort(L, R: Integer);
var
  I, J, p: Integer;
  Save: TCollectionItem;
//  Save: Pointer;
  SortList: TList;
begin
  //This cast allows us to get at the private elements in the base class
  SortList := TShadowedCollection(Self).FItems;
  repeat
    I := L;
    J := R;
    P := (L + R) shr 1;
    repeat
      while Compare(Items[I], Items[P]) < 0 do
        Inc(I);
      while Compare(Items[J], Items[P]) > 0 do
        Dec(J);
      if I <= J then
      begin
//        Save              := SortList.Items[I];
//        SortList.Items[I] := SortList.Items[J];
//        SortList.Items[J] := Save;
        Save             := SortList.List[I];
        SortList.List[I] := SortList.List[J];
        SortList.List[J] := Save;
        if P = I then
          P := J
        else if P = J then
          P := I;
        Inc(I);
        Dec(J);
      end;
    until I > J;
    if L < J then
      QuickSort(L, J);
    L := I;
  until I >= R;
end;

procedure TGutters.Sort;
begin
  if Count > 1 then QuickSort(0, pred(Count));
end;

{ TLineLimitAttributes }

constructor TLineLimitAttributes.Create(AOwner: TWMCustomEditor);
begin
  inherited Create;
  FEditor := AOwner;

  FColor           := clBtnFace;
  FDivisionColor   := clGray;
  FDivisionVisible := False;
  FLimitWidth      := 0;
  FLimitEnabled    := False;
  FVisible         := False;
end;

procedure TLineLimitAttributes.SetColor(Value: TColor);
begin
  if FColor <> Value then
  begin
    FColor := Value;
    FEditor.Invalidate;
  end;
end;

procedure TLineLimitAttributes.SetDivisionColor(Value: TColor);
begin
  if FDivisionColor <> Value then
  begin
    FDivisionColor := Value;
    FEditor.Invalidate;
  end;
end;

procedure TLineLimitAttributes.SetDivisionVisible(Value: Boolean);
begin
  if FDivisionVisible <> Value then
  begin
    FDivisionVisible := Value;
    FEditor.Invalidate;
  end;
end;

procedure TLineLimitAttributes.SetLimitWidth(Value: Integer);
begin
  if FLimitWidth <> Value then
  begin
    FLimitWidth := Value;
    ApplyChanged(FLimitEnabled);
//    FEditor.RecreateWnd;
  end;
end;

procedure TLineLimitAttributes.SetLimitEnabled(Value: Boolean);
begin
  if FLimitEnabled <> Value then
  begin
    FLimitEnabled := Value;
    ApplyChanged(FLimitEnabled);
//    FEditor.RecreateWnd;
  end;
end;

procedure TLineLimitAttributes.SetVisible(Value: Boolean);
begin
  if FVisible <> Value then
  begin
    FVisible := Value;
    ApplyChanged(FLimitEnabled);
//    FEditor.RecreateWnd;
  end;
end;

procedure TLineLimitAttributes.ApplyChanged(Active: Boolean);
var
  W: Integer;
begin
  FEditor.HandleNeeded; { we REALLY need the handle for BiDi }
  if FEditor.HandleAllocated then
  begin
    if Active then
    begin
      if FEditor.GutterAttributes.Visible then
        W := FEditor.GutterAttributes.Width + FLimitWidth
      else
        W := FLimitWidth;

        if (FEditor.ClientWidth - W) > 0 then
          SendMessage(FEditor.Handle, EM_SETMARGINS, EC_RIGHTMARGIN, MakeLong(0, FEditor.ClientWidth - W))
        else
          SendMessage(FEditor.Handle, EM_SETMARGINS, EC_RIGHTMARGIN, MakeLong(0, 0));

      if not (csDesigning in FEditor.ComponentState) then
      begin
//        Inc(W, FEditor.BorderWidth);

//        if (GetWindowLong(FEditor.Handle, GWL_STYLE) or WS_BORDER) > 0 then
//          Inc(W, 1);

        Inc(W, FEditor.BorderWidth * 2);

        if FEditor.BorderStyle = bsSingle then
        begin
          Inc(W, 3 * 2);
          if FEditor.Ctl3D then
            Dec(W, 1 * 2);
        end;

        if FEditor.BevelKind <> bkNone then
        begin
          if (FEditor.BevelInner <> bvNone) then
          begin
            if (beLeft in FEditor.BevelEdges) then
              Inc(W, FEditor.BevelWidth);
            if (beRight in FEditor.BevelEdges) then
              Inc(W, FEditor.BevelWidth);
          end;
          if (FEditor.BevelOuter <> bvNone) then
          begin
            if (beLeft in FEditor.BevelEdges) then
              Inc(W, FEditor.BevelWidth);
            if (beRight in FEditor.BevelEdges) then
              Inc(W, FEditor.BevelWidth);
          end;
        end;

        if (GetWindowLong(FEditor.Handle, GWL_STYLE) and WS_VSCROLL) <> 0 then
          Inc(W, GetSystemMetrics(SM_CXVSCROLL));

        if (FEditor.Width < W) then
          FEditor.Constraints.MinWidth := W;
      end;
    end
    else
    begin
      SendMessage(FEditor.Handle, EM_SETMARGINS, EC_RIGHTMARGIN, MakeLong(0, 0));
    end;
  end
  else FEditor.RecreateWnd;
end;

procedure TLineLimitAttributes.Assign(Source: TPersistent);
var
  I: Integer;
begin
  if Source is TLineLimitAttributes then
  begin
    Color := TLineLimitAttributes(Source).Color;
    DivisionColor := TLineLimitAttributes(Source).DivisionColor;
    DivisionVisible := TLineLimitAttributes(Source).DivisionVisible;
    LimitWidth := TLineLimitAttributes(Source).LimitWidth;
    LimitEnabled := TLineLimitAttributes(Source).LimitEnabled;
    Visible := TLineLimitAttributes(Source).Visible;
  end
  else inherited Assign(Source);
end;

{ TConversion }

constructor TConversion.Create;
begin
  inherited Create;
end;

function TConversion.ConvertReadStream(Stream: TStream;
  Buffer: TConversionBuffer; BufSize: Integer): Integer;
begin
  Result := Stream.Read(Buffer{$IFNDEF CLR}[0]{$ENDIF}, BufSize);
end;

function TConversion.ConvertWriteStream(Stream: TStream;
  Buffer: TConversionBuffer; BufSize: Integer): Integer;
begin
  Result := Stream.Write(Buffer{$IFNDEF CLR}[0]{$ENDIF}, BufSize);
end;

{ TWMEditorStrings }

const
  ReadError = $0001;
  WriteError = $0002;
  NoError = $0000;

type
  TWMEditorStrings = class(TStrings)
  private
    FEditor: TWMCustomEditor;
    FPlainText: Boolean;
    FConverter: TConversion;
    procedure EnableChange(const Value: Boolean);
  protected
    function Get(Index: Integer): string; override;
    function GetCount: Integer; override;
    procedure Put(Index: Integer; const S: string); override;
    procedure SetUpdateState(Updating: Boolean); override;
    procedure SetTextStr(const Value: string); override;
  public
    destructor Destroy; override;
    procedure Clear; override;
    procedure AddStrings(Strings: TStrings); override;
    procedure Delete(Index: Integer); override;
    procedure Insert(Index: Integer; const S: string); override;
    procedure LoadFromFile(const FileName: string; Encoding: TEncoding); override;
    procedure LoadFromStream(Stream: TStream; Encoding: TEncoding); override;
    procedure SaveToFile(const FileName: string; Encoding: TEncoding); override;
    procedure SaveToStream(Stream: TStream; Encoding: TEncoding); override;
    property PlainText: Boolean read FPlainText write FPlainText;
  end;

destructor TWMEditorStrings.Destroy;
begin
  FConverter.Free;
  inherited Destroy;
end;

procedure TWMEditorStrings.AddStrings(Strings: TStrings);
var
  SelChange: TNotifyEvent;
begin
  SelChange := FEditor.OnSelectionChange;
  FEditor.OnSelectionChange := nil;
  try
    inherited AddStrings(Strings);
  finally
    FEditor.OnSelectionChange := SelChange;
  end;
end;

function TWMEditorStrings.GetCount: Integer;
begin
  Result := SendMessage(FEditor.Handle, EM_GETLINECOUNT, 0, 0);
  if SendMessage(FEditor.Handle, EM_LINELENGTH, SendMessage(FEditor.Handle,
    EM_LINEINDEX, Result - 1, 0), 0) = 0 then Dec(Result);
end;

function TWMEditorStrings.Get(Index: Integer): string;
{$IFDEF CLR}
const
  MaxLineBytes = 4096 * 2;
var
  L: Integer;
begin
  L := SendGetTextMessage(FEditor.Handle, EM_GETLINE, Index, Result, MaxLineBytes);
  if (L >= 1) and (Result[L] = #13) then
    SetLength(Result, L - 1);
{$ELSE}
var
  Text: array[0..4095] of Char;
  L: Integer;
begin
  Word((@Text)^) := Length(Text);
  L := SendMessage(FEditor.Handle, EM_GETLINE, Index, LPARAM(@Text));
  if (L >= 1) and (Text[L - 1] = #13) then
    Dec(L);
  SetString(Result, Text, L);
{$ENDIF}
end;

procedure TWMEditorStrings.Put(Index: Integer; const S: string);
var
  Selection: TCharRange;
begin
  if Index >= 0 then
  begin
    Selection.cpMin := SendMessage(FEditor.Handle, EM_LINEINDEX, Index, 0);
    if Selection.cpMin <> -1 then
    begin
      Selection.cpMax := Selection.cpMin +
        SendMessage(FEditor.Handle, EM_LINELENGTH, Selection.cpMin, 0);
      SendStructMessage(FEditor.Handle, EM_EXSETSEL, 0, Selection);
      SendTextMessage(FEditor.Handle, EM_REPLACESEL, 0, S);
    end;
  end;
end;

procedure TWMEditorStrings.Insert(Index: Integer; const S: string);

  function CountLineBreaks(const S: string): Integer;
  const
    LB = #13#10;
  var
    P: Integer;
  begin
    Result := 0;
    P := Pos(LB, S);
    while P <> 0 do
    begin
      Inc(Result);
      P := PosEx(LB, S, P + 2);
    end;
  end;

const
  CRLF = #13;
var
  L: Integer;
  Selection: TCharRange;
  Fmt, Str: string;
begin
  if Index >= 0 then
  begin
    Selection.cpMin := SendMessage(FEditor.Handle, EM_LINEINDEX, Index, 0);
    if Selection.cpMin >= 0 then
      Fmt := '%s' + CRLF
    else
    begin
      Selection.cpMin := SendMessage(FEditor.Handle, EM_LINEINDEX, Index - 1, 0);
      if Selection.cpMin < 0 then Exit;
      L := SendMessage(FEditor.Handle, EM_LINELENGTH, Selection.cpMin, 0);
      if L = 0 then Exit;
      Inc(Selection.cpMin, L);
      Fmt := CRLF + '%s';
    end;
    Selection.cpMax := Selection.cpMin;
    SendStructMessage(FEditor.Handle, EM_EXSETSEL, 0, Selection);
    Str := Format(Fmt, [S]);
    SendTextMessage(FEditor.Handle, EM_REPLACESEL, 0, Str);
    // WMEditor 2.0 replaces CRLF pairs with CR. We need to account for that when
    // verifying that the insertion succeeded in case S contains a CRLF pair.
    if FEditor.SelStart <> (Selection.cpMax + Length(Str) - CountLineBreaks(Str)) then
      raise EOutOfResources.Create(sWMEditorInsertError);
  end;
end;

procedure TWMEditorStrings.Delete(Index: Integer);
const
  Empty = '';
var
  Selection: TCharRange;
begin
  if Index < 0 then Exit;
  Selection.cpMin := SendMessage(FEditor.Handle, EM_LINEINDEX, Index, 0);
  if Selection.cpMin <> -1 then
  begin
    Selection.cpMax := SendMessage(FEditor.Handle, EM_LINEINDEX, Index + 1, 0);
    if Selection.cpMax = -1 then
      Selection.cpMax := Selection.cpMin +
        SendMessage(FEditor.Handle, EM_LINELENGTH, Selection.cpMin, 0);
    SendStructMessage(FEditor.Handle, EM_EXSETSEL, 0, Selection);
    SendTextMessage(FEditor.Handle, EM_REPLACESEL, 0, Empty);
  end;
end;

procedure TWMEditorStrings.Clear;
begin
  FEditor.Clear;
end;

procedure TWMEditorStrings.SetUpdateState(Updating: Boolean);
begin
  if FEditor.Showing then
    SendMessage(FEditor.Handle, WM_SETREDRAW, Ord(not Updating), 0);
  if not Updating then begin
    FEditor.Refresh;
    FEditor.Perform(CM_TEXTCHANGED, 0, 0);
  end;
end;

procedure TWMEditorStrings.EnableChange(const Value: Boolean);
var
  EventMask: Longint;
begin
  with FEditor do
  begin
    if Value then
      EventMask := SendMessage(Handle, EM_GETEVENTMASK, 0, 0) or ENM_CHANGE
    else
      EventMask := SendMessage(Handle, EM_GETEVENTMASK, 0, 0) and not ENM_CHANGE;
    SendMessage(Handle, EM_SETEVENTMASK, 0, EventMask);
  end;
end;

procedure TWMEditorStrings.SetTextStr(const Value: string);
begin
  EnableChange(False);
  try
    inherited SetTextStr(Value);
  finally
    EnableChange(True);
  end;
end;

{$IFDEF CLR}
function AdjustLineBreaks(Dest: IntPtr; Source: TBytes; Start, Len: Integer): Integer;
var
  I, J: Integer;
begin
  I := Start; // Position in Source
  J := 0; // Position in Dest
  while I < (Len - 1) do
  begin
    if (Source[I] = 10) and (Source[I + 1] = 0) then
    begin
      // Convert #10 to #13#10
      Marshal.WriteByte(Dest, J, 13);
      Marshal.WriteByte(Dest, J + 1, 0);
      Inc(J, 2);
      Marshal.WriteByte(Dest, J, 10);
      Marshal.WriteByte(Dest, J + 1, 0);
    end
    else
    begin
      Marshal.WriteByte(Dest, J, Source[I]);
      Marshal.WriteByte(Dest, J + 1, Source[I + 1]);
      if (Source[I] = 13) and (Source[I + 1] = 0) then
      begin
        // Convert #13 to #13#10
        Inc(J, 2);
        Marshal.WriteByte(Dest, J, 10);
        Marshal.WriteByte(Dest, J + 1, 0);
        // Skip #10 if preceeded by #13
        if (Source[I + 2] = 10) and (Source[I + 3] = 0) then
          Inc(I, 2);
      end;
    end;
    Inc(I, 2);
    Inc(J, 2);
  end;
  if I = Len - 1 then
  begin
     Marshal.WriteByte(Dest, J, Source[I]);
     Inc(J);
  end;
  Result := J;
end;
{$ELSE}
function AdjustLineBreaks(Dest: PByte; Source: TBytes; Start, Len: Integer): Integer;
var
  P: PByte;
  I: Integer;
begin
  I := Start; // Position in Source
  P := Dest;
  while I < (Len - 1) do
  begin
    if (Source[I] = 10) and (Source[I + 1] = 0) then
    begin
      // Convert #10 to #13#10
      P^ := 13;
      Inc(P);
      P^ := 0;
      Inc(P);
      P^ := 10;
      Inc(P);
      P^ := 0;
      Inc(P);
    end
    else
    begin
      P^ := Source[I];
      Inc(P);
      P^ := Source[I + 1];
      Inc(P);
      if (Source[I] = 13) and (Source[I + 1] = 0) then
      begin
        // Convert #13 to #13#10
        P^ := 10;
        Inc(P);
        P^ := 0;
        Inc(P);
        // Skip #10 if preceeded by #13
        if (Source[I + 2] = 10) and (Source[I + 3] = 0) then
          Inc(I, 2);
      end;
    end;
    Inc(I, 2);
  end;
  if I = Len - 1 then
  begin
    P^ := Source[I];
    Inc(P);
  end;
  Result := P - Dest;
end;
{$ENDIF}

{$IFDEF CLR}
function StreamSave(dwCookie: DWORD_PTR; pbBuff: IntPtr;
  cb: Longint; var pcb: Longint): Longint;
{$ELSE}
function StreamSave(dwCookie: Longint; pbBuff: PByte;
  cb: Longint; var pcb: Longint): Longint; stdcall;
{$ENDIF}
var
  StreamInfo: TWMEditorStreamInfo;
  Buffer: TBytes;
{$IFDEF CLR}
  Handle: GCHandle;
{$ENDIF}
begin
  Result := NoError;
{$IFDEF CLR}
  Handle := GCHandle(IntPtr(dwCookie));
  StreamInfo := TWMEditorStreamInfo(Handle.Target);
{$ELSE}
  StreamInfo := PWMEditorStreamInfo(dwCookie)^;
{$ENDIF}
  try
    pcb := 0;
    if StreamInfo.Converter <> nil then
    begin
      SetLength(Buffer, cb);
{$IFDEF CLR}
      Marshal.Copy(pbBuff, Buffer, 0, cb);
{$ELSE}
      Move(pbBuff^, Buffer[0], cb);
{$ENDIF}
      // Convert from Unicode to Encoding if PlainText is set
      if StreamInfo.PlainText then
      begin
        if StreamInfo.Encoding = nil then
          Buffer := TEncoding.Convert(TEncoding.Unicode, TEncoding.Default, Buffer)
        else
        begin
          if not TEncoding.Unicode.Equals(StreamInfo.Encoding) then
            Buffer := TEncoding.Convert(TEncoding.Unicode, StreamInfo.Encoding, Buffer);
        end;
      end;
      pcb := StreamInfo.Converter.ConvertWriteStream(StreamInfo.Stream, Buffer, Length(Buffer));
      // Length(Buffer) may be different from 'cb' if we converted the char set
      if (pcb <> cb) and (pcb = Length(Buffer)) then
        pcb := cb; // Fake the number of bytes written
    end;
  except
    Result := WriteError;
  end;
end;

{$IFDEF CLR}
function StreamLoad(dwCookie: DWORD_PTR; pbBuff: IntPtr;
  cb: Longint; var pcb: Longint): Longint;
{$ELSE}
function StreamLoad(dwCookie: Longint; pbBuff: PByte;
  cb: Longint; var pcb: Longint): Longint; stdcall;
{$ENDIF}
var
  Buffer, Preamble: TBytes;
  StreamInfo: TWMEditorStreamInfo;
  StartIndex: Integer;
{$IFDEF CLR}
  Handle: GCHandle;
{$ENDIF}
begin
  Result := NoError;
{$IFDEF CLR}
  Handle := GCHandle(IntPtr(dwCookie));
  StreamInfo := TWMEditorStreamInfo(Handle.Target);
{$ELSE}
  StreamInfo := PWMEditorStreamInfo(dwCookie)^;
{$ENDIF}
  SetLength(Buffer, cb + 1);
  cb := cb div 2;
  if (cb mod 2) > 0 then
    cb := cb -1 ;
  StartIndex := 0;
  pcb := 0;
  try
    if StreamInfo.Converter <> nil then
      pcb := StreamInfo.Converter.ConvertReadStream(StreamInfo.Stream, Buffer, cb);
    if pcb > 0 then
    begin
      Buffer[pcb] := 0;
      if Buffer[pcb - 1] = 13 then
      begin
        Buffer[pcb - 1] := 0;
        Dec(pcb);
      end;

      // Convert from desired Encoding to Unicode
      if StreamInfo.PlainText then
      begin
        if StreamInfo.Encoding = nil then
        begin
          Buffer := TEncoding.Convert(TEncoding.Default, TEncoding.Unicode, Buffer, 0, pcb);
          pcb := Length(Buffer);
        end
        else
        begin
          if not TEncoding.Unicode.Equals(StreamInfo.Encoding) then
          begin
            Buffer := TEncoding.Convert(StreamInfo.Encoding, TEncoding.Unicode, Buffer, 0, pcb);
            pcb := Length(Buffer);
          end;
          // If Unicode preamble is present, set StartIndex to skip over it
          Preamble := TEncoding.Unicode.GetPreamble;
          if (pcb >= 2) and (Buffer[0] = Preamble[0]) and (Buffer[1] = Preamble[1]) then
            StartIndex := 2;
        end;
      end;
      pcb := AdjustLineBreaks(pbBuff, Buffer, StartIndex, pcb);
    end;
  except
    Result := ReadError;
  end;
end;

function ContainsPreamble(Stream: TStream; Signature: TBytes): Boolean;
var
  Buffer: TBytes;
  I, LBufLen, LSignatureLen, LPosition: Integer;
begin
  Result := True;
  LSignatureLen := Length(Signature);
  LPosition := Stream.Position;
  try
    SetLength(Buffer, LSignatureLen);
{$IFDEF CLR}
    LBufLen := Stream.Read(Buffer, LSignatureLen);
{$ELSE}
    LBufLen := Stream.Read(Buffer[0], LSignatureLen);
{$ENDIF}
  finally
    Stream.Position := LPosition;
  end;

  if LBufLen = LSignatureLen then
  begin
    for I := 1 to LSignatureLen do
      if Buffer[I - 1] <> Signature [I - 1] then
      begin
        Result := False;
        Break;
      end;
  end
  else
    Result := False;
end;

procedure TWMEditorStrings.LoadFromStream(Stream: TStream; Encoding: TEncoding);
var
  EditStream: TEditStream;
  Position: Longint;
  TextType: Longint;
  StreamInfo: TWMEditorStreamInfo;
  Converter: TConversion;
{$IFDEF CLR}
  Handle: GCHandle;
{$ENDIF}
begin
  if Encoding = nil then
  begin
    // Find the appropraite encoding
    if ContainsPreamble(Stream, TEncoding.Unicode.GetPreamble) then
      Encoding := TEncoding.Unicode
    else
      if ContainsPreamble(Stream, TEncoding.BigEndianUnicode.GetPreamble) then
        Encoding := TEncoding.BigEndianUnicode
      else
        if ContainsPreamble(Stream, TEncoding.UTF8.GetPreamble) then
          Encoding := TEncoding.UTF8
        else
          Encoding := TEncoding.Default;
  end;

  StreamInfo.Stream := Stream;
  if FConverter <> nil then
    Converter := FConverter
  else
    Converter := FEditor.DefaultConverter.Create;
  StreamInfo.Converter := Converter;
  StreamInfo.PlainText := PlainText;
  StreamInfo.Encoding := Encoding;
  try
{$IFDEF CLR}
    Handle := GCHandle.Alloc(TObject(StreamInfo));
{$ENDIF}
    try
      with EditStream do
      begin
{$IFDEF CLR}
        dwCookie := DWORD_PTR(IntPtr(Handle));
{$ELSE}
        dwCookie := DWORD_PTR(@StreamInfo);
{$ENDIF}
        pfnCallBack := StreamLoad;
        dwError := 0;
      end;
      Position := Stream.Position;
      if PlainText then
        TextType := SF_TEXT or SF_UNICODE
      else
        TextType := SF_RTF;
      SendGetStructMessage(FEditor.Handle, EM_STREAMIN, TextType, EditStream, True);
    finally
{$IFDEF CLR}
      Handle.Free;
{$ENDIF}
    end;

    if (TextType = SF_RTF) and (EditStream.dwError <> 0) then
    begin
      Stream.Position := Position;
      if PlainText then
        TextType := SF_RTF
      else
        TextType := SF_TEXT or SF_UNICODE;
      StreamInfo.PlainText := not PlainText;
{$IFDEF CLR}
      Handle := GCHandle.Alloc(TObject(StreamInfo));
      try
        EditStream.dwCookie := DWORD_PTR(IntPtr(Handle));
        SendGetStructMessage(FEditor.Handle, EM_STREAMIN, TextType, EditStream, True);
      finally
        Handle.Free;
      end;
{$ELSE}
      SendMessage(FEditor.Handle, EM_STREAMIN, TextType, LPARAM(@EditStream));
{$ENDIF}
      if EditStream.dwError <> 0 then
        raise EOutOfResources.Create(sWMEditorLoadFail);
    end;
    SetEncoding(Encoding); // Keep Encoding in case the stream is saved
  finally
    if FConverter = nil then
      Converter.Free;
  end;
  FEditor.DoSetMaxLength($7FFFFFF0);
end;

procedure TWMEditorStrings.SaveToStream(Stream: TStream; Encoding: TEncoding);
var
  EditStream: TEditStream;
  TextType: Longint;
  StreamInfo: TWMEditorStreamInfo;
  Converter: TConversion;
  Preamble: TBytes;
{$IFDEF CLR}
  Handle: GCHandle;
{$ENDIF}
begin
  if FConverter <> nil then
    Converter := FConverter
  else
    Converter := FEditor.DefaultConverter.Create;
  StreamInfo.Stream := Stream;
  StreamInfo.Converter := Converter;
  StreamInfo.PlainText := PlainText;
  StreamInfo.Encoding := Encoding;
  try
{$IFDEF CLR}
    Handle := GCHandle.Alloc(TObject(StreamInfo));
{$ENDIF}
    try
      with EditStream do
      begin
{$IFDEF CLR}
        dwCookie := DWORD_PTR(IntPtr(Handle));
{$ELSE}
        dwCookie := DWORD_PTR(@StreamInfo);
{$ENDIF}
        pfnCallBack := StreamSave;
        dwError := 0;
      end;
      if PlainText then
      begin
        TextType := SF_TEXT or SF_UNICODE;
        if Encoding <> nil then
        begin
          Preamble := Encoding.GetPreamble;
          if Length(Preamble) > 0 then
{$IFDEF CLR}
            Stream.WriteBuffer(Preamble, Length(Preamble));
{$ELSE}
            Stream.WriteBuffer(Preamble[0], Length(Preamble));
{$ENDIF}
        end;
      end
      else
        TextType := SF_RTF;
      SendGetStructMessage(FEditor.Handle, EM_STREAMOUT, TextType, EditStream, True);
      if EditStream.dwError <> 0 then
        raise EOutOfResources.Create(sWMEditorSaveFail);
    finally
{$IFDEF CLR}
      Handle.Free;
{$ENDIF}
    end;
  finally
    if FConverter = nil then Converter.Free;
  end;
end;

procedure TWMEditorStrings.LoadFromFile(const FileName: string; Encoding: TEncoding);
var
  I: Integer;
  Ext: string;
  Convert, LConvert: TConversionFormat;
begin
  Ext := WideLowerCase(ExtractFileExt(Filename));
{$IFDEF CLR}
  Borland.Delphi.System.Delete(Ext, 1, 1);
{$ELSE}
  System.Delete(Ext, 1, 1);
{$ENDIF}

  Convert := TextConversionFormat;
  for I := 0 to ConversionFormatList.Count - 1 do
  begin
{$IFDEF CLR}
    LConvert := TConversionFormat(ConversionFormatList[I]);
{$ELSE}
    LConvert := PConversionFormat(ConversionFormatList[I])^;
{$ENDIF}
    if LConvert.Extension = Ext then
    begin
      Convert := LConvert;
      Break;
    end;
  end;

  if FConverter = nil then
    FConverter := Convert.ConversionClass.Create;
  try
    inherited LoadFromFile(FileName, Encoding);
  except
    FConverter.Free;
    FConverter := nil;
    raise;
  end;
  FEditor.DoSetMaxLength($7FFFFFF0);
end;

procedure TWMEditorStrings.SaveToFile(const FileName: string; Encoding: TEncoding);
var
  I: Integer;
  Ext: string;
  Convert, LConvert: TConversionFormat;
begin
  Ext := WideLowerCase(ExtractFileExt(Filename));
{$IFDEF CLR}
  Borland.Delphi.System.Delete(Ext, 1, 1);
{$ELSE}
  System.Delete(Ext, 1, 1);
{$ENDIF}

  Convert := TextConversionFormat;
  for I := 0 to ConversionFormatList.Count - 1 do
  begin
{$IFDEF CLR}
    LConvert := TConversionFormat(ConversionFormatList[I]);
{$ELSE}
    LConvert := PConversionFormat(ConversionFormatList[I])^;
{$ENDIF}
    if LConvert.Extension = Ext then
    begin
      Convert := LConvert;
      Break;
    end;
  end;

  if FConverter = nil then
    FConverter := Convert.ConversionClass.Create;
  try
    inherited SaveToFile(FileName, Encoding);
  except
    FConverter.Free;
    FConverter := nil;
    raise;
  end;
end;

{ TWMEditor }

function IsInDelimiterList(Value: Char): Boolean;
begin
  Result := (Value in WBC_DELIMITERS);
end;

function IsInLineBreakerList(Value: Char): Boolean;
begin
  Result := (Value in WBC_LINEBREAKERS);
end;

// 한글과영문이 바로 붙어있을 경우 WordBreak로 인식하도록 수정해야함
// 예) 동해물과123
function NewWordBreakProc(lpch: PChar; ichCurrent: Integer; cch: Integer; Code: Integer): Integer;
                          {$IFDEF WIN32} stdcall; {$ELSE} ; export; {$ENDIF}
var
  Found: Boolean;
  InitialPos: Integer;
begin
  Found := False;
  InitialPos := ichCurrent;
  Result := 0;

  case Code of
    WB_LEFT:
      begin
        if WBType = wbWord then
        begin
          while (not (IsInDelimiterList(lpch[ichCurrent])) and (ichCurrent > 0)) do Dec(ichCurrent);
          if (ichCurrent > 0) then
            Result := Succ(ichCurrent)
          else Result := 1;
        end
        else
        begin
          Result := ichCurrent;
        end;
      end;

    WB_RIGHT:
      begin
        if WBType = wbWord then
        begin
          while (not (IsInDelimiterList(lpch[ichCurrent])) and (ichCurrent > 0)) do Dec(ichCurrent);
          if (ichCurrent > 0) then
            Result := ichCurrent + 1
          else Result := 1;
        end
        else
        begin
          Result := ichCurrent;
        end;
      end;

    WB_ISDELIMITER:
      begin
        Result := Integer(IsInDelimiterList(lpch[ichCurrent]));
      end;

    WB_CLASSIFY:
      begin
        if (lpch^ in WBC_WHITESPACE) then Result := WBF_ISWHITE or WB_CLASS_WHITESPACE
        else if (lpch^ in WBC_DELIMITERS) then Result := WBF_BREAKAFTER or WB_CLASS_DELIMITER
        else if (lpch^ in WBC_LINEBREAKERS) then Result := WBF_BREAKLINE or WB_CLASS_DELIMITER
        else Result := WB_CLASS_NORMALCHAR;
      end;

    WB_MOVEWORDLEFT:
      begin
        Dec(ichCurrent);
        Found := False;
        while IsInDelimiterList(lpch[ichCurrent]) do Dec(ichCurrent);

        while (ichCurrent < cch) and not (Found) and (ichCurrent >= 0) do
        begin
          Found := IsInDelimiterList(lpch[ichCurrent]) or IsInLineBreakerList(lpch[ichCurrent]);
          if (Found and (ichCurrent >= 0)) then
            Result := Succ(ichCurrent)
          else
          begin
            Result := 0;
            Dec(ichCurrent);
          end;
        end;
      end;

    WB_MOVEWORDRIGHT:
      begin
        if not(IsInDelimiterList(lpch[ichCurrent])) then
        begin
          while (not (IsInDelimiterList(lpch[ichCurrent])) and
                 not (IsInLineBreakerList(lpch[ichCurrent])) and
                 (ichCurrent < cch)) do
          begin
            Inc(ichCurrent);
          end;
        end;
        while (IsInDelimiterList(lpch[ichCurrent]) and (ichCurrent <  cch)) do Inc(ichCurrent);
        if (ichCurrent <= cch) then
          Result := ichCurrent
        else Result := 0;
      end;

    WB_LEFTBREAK:
      begin
        if WBType = wbWord then
        begin
          while (not (IsInDelimiterList(lpch[ichCurrent])) and (ichCurrent > 0)) do Dec(ichCurrent);
          if (ichCurrent > 0) then
            Result := ichCurrent
          else Result := 0;
        end
        else
        begin
          Result := ichCurrent;
        end;
      end;

    WB_RIGHTBREAK:
      begin
        if WBType = wbWord then
        begin
          while (not (isInDelimiterList(lpch[ichCurrent])) and (ichCurrent <cch)) do Inc(ichCurrent);
          if (ichCurrent > 0) then
            Result := ichCurrent
          else Result := 0;
        end
        else
        begin
          Result := ichCurrent;
        end;
      end;
  end;
end;

class constructor TWMCustomEditor.Create;
begin
  TCustomStyleEngine.RegisterStyleHook(TWMCustomEditor, TWMEditorStyleHook);
end;

constructor TWMCustomEditor.Create(AOwner: TComponent);
var
  DC: HDC;
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csNeedsBorderPaint];
  FSelAttributes := TTextAttributes.Create(Self, atSelected);
  FDefAttributes := TTextAttributes.Create(Self, atDefaultText);
  FParagraph := TParaAttributes.Create(Self);
  FWMEditorStrings := TWMEditorStrings.Create;
  TWMEditorStrings(FWMEditorStrings).FEditor := Self;
  TabStop := True;
  Width := 185;
  Height := 89;
  AutoSize := False;
  DoubleBuffered := False;
  ParentDoubleBuffered := False;
  FHideSelection := True;
  HideScrollBars := True;
  DC := GetDC(0);
  FScreenLogPixels := GetDeviceCaps(DC, LOGPIXELSY);
  DefaultConverter := TConversion;
  ReleaseDC(0, DC);
  FOldParaAlignment := Alignment;
  Perform(CM_PARENTBIDIMODECHANGED, 0, 0);

  FCanvas := TControlCanvas.Create;
  FCanvas.Control := Self;
  FGutterAttributes := TGutterAttributes.Create(Self);
  FLineLimitAttributes := TLineLimitAttributes.Create(Self);

  FWordBreakType := wbWord;
  WBType := FWordBreakType;

  FUndoEnabled := True;

  FAllowInPlace := True;
  FAllowObjects := True;
  FCallback := TRichEditOleCallback.Create(Self);

  FGutters := TGutters.Create(Self, TGutter);

  FPastePosStack := TStack.Create;
  FPasteExecFlag := False;
end;

class destructor TWMCustomEditor.Destroy;
begin
  TCustomStyleEngine.UnRegisterStyleHook(TWMCustomEditor, TWMEditorStyleHook);
end;

destructor TWMCustomEditor.Destroy;
begin
  while FPastePosStack.Count > 0 do
    Dispose(FPastePosStack.Pop);
  FPastePosStack.Free;

  FGutters.Free;

  FCanvas.Free;
  FGutterAttributes.Free;
  FLineLimitAttributes.Free;

  FSelAttributes.Free;
  FDefAttributes.Free;
  FParagraph.Free;
  FWMEditorStrings.Free;
  FMemStream.Free;
  inherited Destroy;
  TRichEditOleCallback(FCallback).Free;
end;

procedure TWMCustomEditor.Clear;
begin
  inherited Clear;
  Modified := False;
end;

function TWMCustomEditor.GetActiveLineNo;
begin
  Result := SendMessage(Handle, EM_LINEFROMCHAR, WPARAM(-1), 0);
end;

procedure TWMCustomEditor.CreateParams(var Params: TCreateParams);
const
  HideScrollBars: array[Boolean] of DWORD = (ES_DISABLENOSCROLL, 0);
  HideSelections: array[Boolean] of DWORD = (ES_NOHIDESEL, 0);
  Transparents: array[Boolean] of DWORD = (0, WS_EX_TRANSPARENT);

{$IFNDEF CLR}
{$IF NOT DEFINED(UNICODE)}
  RichEditClassName = 'RICHEDIT20A';
{$ELSE}
  RichEditClassName = 'RICHEDIT20W';
{$ENDIF}
{$ELSE}
var
  RichEditClassName: string;
{$ENDIF}
begin
{$IFDEF CLR}
  if not Assigned(HandleWrapper) then
    HandleWrapper := THandleWrapper.Create;
  HandleWrapper.InitializeRichEd20;
  if Marshal.SystemDefaultCharSize = 1 then
    RichEditClassName := 'RICHEDIT20A'
  else
    RichEditClassName := 'RICHEDIT20W';
{$ELSE}
  if FRichEditModule = 0 then
  begin
    FRichEditModule := LoadLibrary(RichEditModuleName);
    if FRichEditModule <= HINSTANCE_ERROR then FRichEditModule := 0;
  end;
{$ENDIF}
  inherited CreateParams(Params);

  CreateSubClass(Params, RichEditClassName);
  with Params do
  begin
    Style := Style or HideScrollBars[FHideScrollBars] or
      HideSelections[HideSelection];
    WindowClass.style := WindowClass.style and not (CS_HREDRAW or CS_VREDRAW);

//    ExStyle := ExStyle or Transparents[FGutterAttributes.FVisible or FLineLimitAttributes.FVisible];
  end;
end;

[UIPermission(SecurityAction.LinkDemand, Window=UIPermissionWindow.AllWindows)]
procedure TWMCustomEditor.CreateWnd;
var
  DesignMode: Byte;
  Plain, WasModified: Boolean;
  W: Integer;
begin
  WasModified := inherited Modified;
  inherited CreateWnd;
  if (SysLocale.FarEast) and not (SysLocale.PriLangID = LANG_JAPANESE) then
    Font.Charset := GetDefFontCharSet;
  SendMessage(Handle, EM_SETEVENTMASK, 0,
    ENM_CHANGE or ENM_SELCHANGE or ENM_REQUESTRESIZE or
    ENM_PROTECTED or ENM_KEYEVENTS);
  SendMessage(Handle, EM_SETBKGNDCOLOR, 0, ColorToRGB(Color));
  if FMemStream <> nil then
  begin
    Plain := PlainText;
    FMemStream.ReadBuffer(DesignMode, SizeOf(DesignMode));
    PlainText := Boolean(DesignMode) or Plain;
    try
      Lines.LoadFromStream(FMemStream, TEncoding.Unicode);
      FMemStream.Free;
      FMemStream := nil;
    finally
      PlainText := Plain;
    end;
    SelStart := FOldSelStart;
    SelLength := FOldSelLength;
  end;
  Modified := WasModified;

  SetWindowLong(Handle, GWL_EXSTYLE, GetWindowLong(Handle, GWL_EXSTYLE) or WS_EX_TRANSPARENT or WS_OVERLAPPEDWINDOW);
{  if GutterAttributes.Visible then
  begin
    SendMessage(Handle, EM_SETMARGINS, EC_LEFTMARGIN, MakeLong(GutterAttributes.Width, 0));
  end;

  if LineLimitAttributes.LimitEnabled then
  begin
    if GutterAttributes.Visible then
      W := GutterAttributes.Width + LineLimitAttributes.LimitWidth
    else
      W := LineLimitAttributes.LimitWidth;
    Constraints.MinWidth := W;
    SendMessage(Handle, EM_SETMARGINS, EC_RIGHTMARGIN, MakeLong(0, ClientWidth - W));
  end; }

  GutterAttributes.ApplyChanged(GutterAttributes.Visible);
  LineLimitAttributes.ApplyChanged(LineLimitAttributes.LimitEnabled);

  FOrgWordBreakProc := Pointer(SendMessage(Handle,
                                           EM_GETWORDBREAKPROC,
                                           0,
                                           0));
  {$IFDEF WIN32}
    FNewWordBreakProc := @NewWordBreakProc;
  {$ELSE}
    FNewWordBreakProc := MakeProcInstance(@NewWordBreakProc,
                                          hInstance);
  {$ENDIF}
  SendMessage(Handle, EM_SETWORDBREAKPROC, 0, Longint(FNewWordBreakProc));

  // OleCallback
  if FAllowObjects then
  begin
    SendMessage(Handle, EM_SETOLECALLBACK, 0,
      LParam(TRichEditOleCallback(FCallback) as IRichEditOleCallback));
  end;

  SendMessage(Handle, EM_GETOLEINTERFACE, 0, LPARAM(@FRichEditOle));
  if (FRichEditOle <> nil) then
    FRichEditOle.QueryInterface(IID_ITextDocument, FTextDocument);
end;

procedure TWMCustomEditor.DestroyWnd;
var
  Plain, DesignMode: Boolean;
begin
  FTextDocument := nil;
  FRichEditOle := nil;

  SendMessage(Handle, EM_SETWORDBREAKPROC, 0, Longint(@FOrgWordBreakProc));
  {$IFNDEF WIN32}
    FreeProcInstance(NewWordBreakProc);
  {$ENDIF}

  if (csRecreating in ControlState) then
  begin
    FModified := Modified;
    FMemStream := TMemoryStream.Create;
    Plain := PlainText;
    DesignMode := (csDesigning in ComponentState);
    PlainText := DesignMode or Plain;
    FOldSelLength := SelLength;
    FOldSelStart := SelStart;

    FOldText := Text;
    FOldLineCount := SendMessage(Handle, EM_GETLINECOUNT, 0, 0);//Lines.Count;

    FMemStream.WriteBuffer(DesignMode, SizeOf(DesignMode));
    try
      Lines.SaveToStream(FMemStream, TEncoding.Unicode);
      FMemStream.Position := 0;
    finally
      PlainText := Plain;
    end;
  end;
  inherited DestroyWnd;
end;

procedure TWMCustomEditor.WMNCDestroy(var Message: TWMNCDestroy);
begin
  inherited;
end;

procedure TWMCustomEditor.WMSetFont(var Message: TWMSetFont);
begin
  FDefAttributes.Assign(Font);
end;

procedure TWMCustomEditor.WMRButtonUp(var Message: TWMRButtonUp);
begin
  // RichEd20 does not pass the WM_RBUTTONUP message to defwndproc,
  // so we get no WM_CONTEXTMENU message.  Simulate message here.
  if Win32MajorVersion < 5 then
    Perform(WM_CONTEXTMENU, Handle,
      PointToLParam(ClientToScreen(SmallPointToPoint(Message.Pos))));
  inherited;
end;

procedure TWMCustomEditor.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  UpdateRect: TRect;
  Rgn: HRGN;
  ToBeErased: Boolean;
  L: Integer;
  DC: THandle;
  PS: TPaintStruct;
begin
  inherited;

  DC := Message.DC;
  if DC = 0 then DC := BeginPaint(Handle, PS);
  FCanvas.Handle := DC;

  Message.Result := 1;

{    if not GetUpdateRect(Handle, UpdateRect, ToBeErased) then
      UpdateRect := Rect(0, 0, ClientWidth, ClientHeight);
    with UpdateRect do
      Rgn := CreateRectRgn(Left, Top, Right, Bottom);
    SelectClipRgn(FCanvas.Handle, Rgn); }

  if GutterAttributes.Visible then
  begin
    if (GutterAttributes.DivisionVisible) then
      UpdateRect := Rect(0, 0, GutterAttributes.Width - 1, ClientHeight)
    else
      UpdateRect := Rect(0, 0, GutterAttributes.Width, ClientHeight);

    FCanvas.Brush.Color := GutterAttributes.Color;
    FCanvas.FillRect(UpdateRect);

    if (GutterAttributes.DivisionVisible) then
    begin
      FCanvas.Pen.Color := GutterAttributes.DivisionColor;
      FCanvas.Polyline([Point(GutterAttributes.Width - 1, 0), Point(GutterAttributes.Width - 1, ClientHeight)]);
    end;
  end;

  if (LineLimitAttributes.Visible) then
  begin
    if (GutterAttributes.Visible) then
      L := GutterAttributes.Width + LineLimitAttributes.LimitWidth
    else
      L := LineLimitAttributes.LimitWidth;

    if (LineLimitAttributes.DivisionVisible) then
      UpdateRect := Rect(L + 1, 0, ClientWidth, ClientHeight)
    else
      UpdateRect := Rect(L, 0, ClientWidth, ClientHeight);

    FCanvas.Brush.Color := LineLimitAttributes.Color;
    FCanvas.FillRect(UpdateRect);

    if (LineLimitAttributes.DivisionVisible) then
    begin
      FCanvas.Pen.Color := LineLimitAttributes.DivisionColor;
      FCanvas.Polyline([Point(L, 0), Point(L, ClientHeight)]);
    end;
  end;
  if Message.DC = 0 then EndPaint(Handle, PS);

{    FCanvas.Handle := Message.DC;
    Message.Result := 1;

    UpdateRect := Rect(0 + 200, 0, ClientWidth, ClientHeight);
    FCanvas.Brush.Color := clYellow;
    FCanvas.FillRect(UpdateRect);  }
end;

procedure TWMCustomEditor.WMSize(var Message: TWMSize);
var
  W: Integer;
  R: TRect;
begin
  LineLimitAttributes.ApplyChanged(LineLimitAttributes.LimitEnabled);
  inherited;

{  R := ClientRect;
  if GutterAttributes.Visible then R.Left := GutterAttributes.Width;
  if LineLimitAttributes.Visible then R.Right := GutterAttributes.Width + LineLimitAttributes.LimitWidth;

  InvalidateRect(Handle, R, True); }
//  LineLimitAttributes.ApplyChanged(LineLimitAttributes.LimitEnabled);
//  Invalidate;
end;

procedure TWMCustomEditor.WMVScroll(var Message: TWMVScroll);
var
  R: TRect;
begin
  inherited;
{  R := ClientRect;
  if GutterAttributes.Visible then R.Left := GutterAttributes.Width;
  if LineLimitAttributes.Visible then R.Right := GutterAttributes.Width + LineLimitAttributes.LimitWidth;

  InvalidateRect(Handle, R, True); }
end;

procedure TWMCustomEditor.WMLButtonDown(var Message: TWMLButtonDown);
begin
  if (GutterAttributes.Visible) and (Message.XPos < GutterAttributes.Width) then
    exit;
  inherited;
end;

procedure TWMCustomEditor.WMLButtonDblClk(var Message: TWMMouse);
begin
  if (GutterAttributes.Visible) and (Message.XPos < GutterAttributes.Width) then
    exit;
  inherited;
end;

procedure TWMCustomEditor.WMPaste(var Message: TWMPaste);
begin
  if (CanPaste) then FPasteExecFlag := True;
  inherited;
end;

procedure TWMCustomEditor.WMUndo(var Message: TWMUndo);
var
  PPastePos: PInteger;
begin
  if (UndoName = unPaste) then
    if FPastePosStack.Count > 0 then
    begin
      PPastePos := FPastePosStack.Pop;
      SelStart := PPastePos^;
      Dispose(PPastePos);
    end;
  inherited;
end;

procedure TWMCustomEditor.CMFontChanged(var Message: TMessage);
begin
  FDefAttributes.Assign(Font);
end;

procedure TWMCustomEditor.DoSetMaxLength(Value: Integer);
begin
  SendMessage(Handle, EM_EXLIMITTEXT, 0, Value);
end;

function TWMCustomEditor.GetCaretPos;
var
  CharRange: TCharRange;
begin
  SendGetStructMessage(Handle, EM_EXGETSEL, 0, CharRange);
  Result.X := CharRange.cpMax;
  Result.Y := SendMessage(Handle, EM_EXLINEFROMCHAR, 0, Result.X);
  Result.X := Result.X - SendMessage(Handle, EM_LINEINDEX, WPARAM(-1), 0);
end;

procedure TWMCustomEditor.SetCaretPos(const Value: TPoint);
var
  CharRange: TCharRange;
begin
  CharRange.cpMin := SendMessage(Handle, EM_LINEINDEX, Value.y, 0) + Value.x;
  CharRange.cpMax := CharRange.cpMin;
  SendStructMessage(Handle, EM_EXSETSEL, 0, CharRange);
end;

function TWMCustomEditor.GetSelLength: Integer;
var
  CharRange: TCharRange;
begin
  SendGetStructMessage(Handle, EM_EXGETSEL, 0, CharRange);
  Result := CharRange.cpMax - CharRange.cpMin;
end;

function TWMCustomEditor.GetSelStart: Integer;
var
  CharRange: TCharRange;
begin
  SendGetStructMessage(Handle, EM_EXGETSEL, 0, CharRange);
  Result := CharRange.cpMin;
end;

{$IFDEF CLR}
function TWMCustomEditor.GetSelTextBuf(var Buffer: string; BufSize: Integer): Integer;
{$ELSE}
function TWMCustomEditor.GetSelTextBuf(Buffer: PChar; BufSize: Integer): Integer;
{$ENDIF}
var
  S: string;
begin
  S := GetSelText;
  Result := Length(S);
  if BufSize <= Length(S) then Result := BufSize - 1;
{$IFDEF CLR}
  Buffer := Copy(S, 1, Result);
{$ELSE}
  StrPLCopy(Buffer, S, Result);
{$ENDIF}
end;

procedure TWMCustomEditor.UndoSuspend;
begin
  if Assigned(FTextDocument) then
  begin
    FTextDocument.Undo(tomSuspend);
    FUndoEnabled := False;
  end;
end;

procedure TWMCustomEditor.UndoResume;
begin
  if Assigned(FTextDocument) then
  begin
    FTextDocument.Undo(tomResume);
    FUndoEnabled := True;
  end;
end;

procedure TWMCustomEditor.SpellCheck(AStartPos, ALength: Integer; ACheck: Boolean);
begin
  UndoSuspend;
  try
    SelStart  := AStartPos;
    SelLength := ALength;
    if ACheck then
      SelAttributes.UnderLineStyle := CFU_UNDERLINEWAVE or $50
    else SelAttributes.UnderLineStyle := $0;
  finally
    UndoResume;
  end;
end;

function TWMCustomEditor.AddLine(S: String): Integer;
var
  Selection: TCharRange;
begin
  UndoSuspend;
  Result := SendMessage(Handle, EM_GETLINECOUNT, 0, 0);
  Selection.cpMin := SendMessage(Handle, EM_LINEINDEX, Result - 1, 0);
  if Selection.cpMin <> -1 then
  begin
    SelStart := Selection.cpMin +
                SendMessage(Handle, EM_LINELENGTH, Selection.cpMin, 0);
    SendTextMessage(Handle, EM_REPLACESEL, 1, S + #13#10);
  end
  else Result := -1;
  UndoResume;
end;

procedure TWMCustomEditor.InsertLine(Index: Integer; S: String);
var
  Selection: TCharRange;
  L: Integer;
begin
  UndoSuspend;
  if Index >= 0 then
  begin
    Selection.cpMin := SendMessage(Handle, EM_LINEINDEX, Index, 0);
    if Selection.cpMin < 0 then
    begin
      Selection.cpMin := SendMessage(Handle, EM_LINEINDEX, Index - 1, 0);
      if Selection.cpMin < 0 then exit;
      L := SendMessage(Handle, EM_LINELENGTH, Selection.cpMin, 0);
      if L = 0 then exit;
      Inc(Selection.cpMin, L);
    end;

    SelStart := Selection.cpMin;
    SendTextMessage(Handle, EM_REPLACESEL, 1, S + #13#10);
  end;
  UndoResume;
end;

procedure TWMCustomEditor.DeleteLine(Index: Integer);
const
  Empty = '';
var
  Selection: TCharRange;
begin
  UndoSuspend;
  if Index < 0 then Exit;
  Selection.cpMin := SendMessage(Handle, EM_LINEINDEX, Index, 0);
  if Selection.cpMin <> -1 then
  begin
    Selection.cpMax := SendMessage(Handle, EM_LINEINDEX, Index + 1, 0);
    if Selection.cpMax = -1 then
      Selection.cpMax := Selection.cpMin +
        SendMessage(Handle, EM_LINELENGTH, Selection.cpMin, 0);
    SendStructMessage(Handle, EM_EXSETSEL, 0, Selection);
    SendTextMessage(Handle, EM_REPLACESEL, 1, Empty);
  end;
  UndoResume;
end;

procedure TWMCustomEditor.InsertGraphic(AGraphic: TGraphic; const Sizeable: Boolean);
var
  OleClientSite: IOleClientSite;
  Storage: IStorage;
  OleObject: IOleObject;
  ReObject: TReObject;
  DataObject: IDataObject;
  Selection: TCharRange;
  FormatEtc: TFormatEtc;
begin
  if HandleAllocated and Assigned(FRichEditOle) then
  begin
    DataObject := TImageDataObject.Create(AGraphic);

    FillChar(ReObject, SizeOf(TReObject), 0);
    IRichEditOle(FRichEditOle).GetClientSite(OleClientSite);
    Storage := nil;
    OleObject := nil;
    try
      CreateStorage(Storage);

      FormatEtc.cfFormat := CF_METAFILEPICT;
      FormatEtc.ptd := nil;
      FormatEtc.dwAspect := DVASPECT_CONTENT;
      FormatEtc.lindex := -1;
      FormatEtc.tymed := TYMED_MFPICT;

      OleCheck(OleCreateStaticFromData(DataObject, IOleObject, OLERENDER_FORMAT,
        @FormatEtc, OleClientSite, Storage, OleObject));
      OleSetContainedObject(OleObject, True);
      try
        FillChar(ReObject, SizeOf(TReObject), #0);
        with ReObject do
        begin
          cbStruct := SizeOf(TReObject);
          cp := REO_CP_SELECTION;
          poleobj := OleObject;
          OleObject.GetUserClassID(clsid);
          pstg := Storage;
          polesite := OleClientSite;
          dvAspect := DVASPECT_CONTENT;
          if Sizeable then
            dwFlags := REO_RESIZABLE;
          //OleCheck(OleSetDrawAspect(OleObject,
          //  Data.dwFlags and PSF_CHECKDISPLAYASICON <> 0,
          //  Data.hMetaPict, dvAspect));
        end;
        SendMessage(Handle, EM_EXGETSEL, 0, LPARAM(@Selection));
        Selection.cpMax := Selection.cpMin + 1;
        OleCheck(IRichEditOle(FRichEditOle).InsertObject(ReObject));
        SendMessage(Handle, EM_EXSETSEL, 0, LPARAM(@Selection));
        IRichEditOle(FRichEditOle).SetDvaspect(
          Longint(REO_IOB_SELECTION), ReObject.dvAspect);
      finally
        ReleaseObject(OleObject);
      end;
    finally
      ReleaseObject(OleClientSite);
      ReleaseObject(Storage);
    end;
  end;
end;

procedure TWMCustomEditor.InsertLinkToFile(const FileName: String; Iconic: Boolean);
var
  Info: TCreateInfo;
begin
  Info.CreateType := ctLinkToFile;
  Info.ShowAsIcon := Iconic;
  Info.IconMetaPict := 0;
  Info.FileName := FileName;
  InsertObjectFromInfo(Info);
end;

procedure TWMCustomEditor.InsertObject(const OleClassName: String; Iconic: Boolean);
var
  Info: TCreateInfo;
begin
  Info.CreateType := ctNewObject;
  Info.ShowAsIcon := Iconic;
  Info.IconMetaPict := 0;
  Info.ClassID := ProgIDToClassID(OleClassName);
  InsertObjectFromInfo(Info);
end;

procedure TWMCustomEditor.InsertObjectFromFile(const FileName: String; Iconic: Boolean);
var
  Info: TCreateInfo;
begin
  Info.CreateType := ctFromFile;
  Info.ShowAsIcon := Iconic;
  Info.IconMetaPict := 0;
  Info.FileName := FileName;
  InsertObjectFromInfo(Info);
end;

procedure TWMCustomEditor.InsertObjectFromInfo(const Info: TCreateInfo);
var
  OleClientSite: IOleClientSite;
  Storage: IStorage;
  OleObject: IOleObject;
  ReObject: TReObject;
  Selection: TCharRange;
begin
  if not Assigned(FRichEditOle) then
    Exit;

  IRichEditOle(FRichEditOle).GetClientSite(OleClientSite);
  Storage := nil;
  OleObject := nil;
  try
    CreateStorage(Storage);
    with Info do
    begin
      case CreateType of
        ctNewObject:
          OleCheck(OleCreate(ClassID, IOleObject, OLERENDER_DRAW, nil,
            OleClientSite, Storage, OleObject));
        ctFromFile:
          OleCheck(OleCreateFromFile(GUID_NULL, PWideChar(FileName), IOleObject,
            OLERENDER_DRAW, nil, OleClientSite, Storage, OleObject));
        ctLinkToFile:
          OleCheck(OleCreateLinkToFile(PWideChar(FileName), IOleObject,
            OLERENDER_DRAW, nil, OleClientSite, Storage, OleObject));
        ctFromData:
          OleCheck(OleCreateFromData(DataObject, IOleObject,
            OLERENDER_DRAW, nil, OleClientSite, Storage, OleObject));
        ctLinkFromData:
          OleCheck(OleCreateLinkFromData(DataObject, IOleObject,
            OLERENDER_DRAW, nil, OleClientSite, Storage, OleObject));
      end;
      try
        if CreateType = ctNewObject then
          OleSetContainedObject(OleObject, True);
        FillChar(ReObject, SizeOf(TReObject), 0);
        with ReObject do
        begin
          cbStruct := SizeOf(TReObject);
          cp := REO_CP_SELECTION;
          poleobj := OleObject;
          OleObject.GetUserClassID(clsid);
          pstg := Storage;
          polesite := OleClientSite;
          dvAspect := DVASPECT_CONTENT;
          dwFlags := REO_RESIZABLE;
          if CreateType = ctNewObject then
            dwFlags := dwFlags or REO_BLANK;
        end;
        OleCheck(OleSetDrawAspect(OleObject, ShowAsIcon,
          IconMetaPict, ReObject.dvAspect));
        SendMessage(Handle, EM_EXGETSEL, 0, LPARAM(@Selection));
        Selection.cpMax := Selection.cpMin + 1;
        OleCheck(IRichEditOle(FRichEditOle).InsertObject(ReObject));
        SendMessage(Handle, EM_EXSETSEL, 0, LPARAM(@Selection));
        SendMessage(Handle, EM_SCROLLCARET, 0, 0);
        IRichEditOle(FRichEditOle).SetDvaspect(
          Longint(REO_IOB_SELECTION), ReObject.dvAspect);
        if CreateType = ctNewObject then
          OleObject.DoVerb(OLEIVERB_SHOW, nil,
            OleClientSite, 0, Handle, ClientRect);
      finally
        ReleaseObject(OleObject);
      end;
    end;
  finally
    ReleaseObject(OleClientSite);
    ReleaseObject(Storage);
  end;
end;

function TWMCustomEditor.GetSelText: string;
var
  LGetTextEx: TGetTextEx;
begin
  SetLength(Result, GetSelLength + 1);
  LGetTextEx.cb := Length(Result) * SizeOf(Char); // Size is in bytes, not chars
  LGetTextEx.Flags := GT_SELECTION;               // Get selected text
  LGetTextEx.codepage := 1200;                    // Return text in Unicode format
  LGetTextEx.lpDefaultChar := nil;
  LGetTextEx.lpUsedDefChar := nil;
  SendEMGetTextExMessage(Handle, EM_GETTEXTEX, LGetTextEx, Result);
end;

procedure TWMCustomEditor.CMBiDiModeChanged(var Message: TMessage);
var
  AParagraph: TParaFormat2;
begin
  HandleNeeded; { we REALLY need the handle for BiDi }
  inherited;
  Paragraph.GetAttributes(AParagraph);
  AParagraph.dwMask := PFM_ALIGNMENT;
  AParagraph.wAlignment := Ord(Alignment) + 1;
  Paragraph.SetAttributes(AParagraph);
end;

procedure TWMCustomEditor.SetHideScrollBars(Value: Boolean);
begin
  if HideScrollBars <> Value then
  begin
    FHideScrollBars := value;
    RecreateWnd;
  end;
end;

procedure TWMCustomEditor.SetHideSelection(Value: Boolean);
begin
  if HideSelection <> Value then
  begin
    FHideSelection := Value;
    SendMessage(Handle, EM_HIDESELECTION, Ord(HideSelection), LPARAM(True));
  end;
end;

procedure TWMCustomEditor.SetSelAttributes(Value: TTextAttributes);
begin
  SelAttributes.Assign(Value);
end;

procedure TWMCustomEditor.SetGutterAttributes(Value: TGutterAttributes);
begin
  GutterAttributes.Assign(Value);
end;

procedure TWMCustomEditor.SetLineLimitAttributes(Value: TLineLimitAttributes);
begin
  LineLimitAttributes.Assign(Value);
end;

procedure TWMCustomEditor.SetWordBreakType(Value: TWordBreakType);
begin
  if FWordBreakType <> Value then
  begin
    FWordBreakType := Value;
    WBType := Value;
  end;
end;

procedure TWMCustomEditor.SetUndoEnabled(Value: Boolean);
begin
  if FUndoEnabled <> Value then
  begin
    FUndoEnabled := Value;
    if FUndoEnabled then UndoResume
    else UndoSuspend;
  end;
end;

procedure TWMCustomEditor.SetAllowObjects(Value: Boolean);
begin
  if FAllowObjects <> Value then
  begin
    FAllowObjects := Value;
    RecreateWnd;
  end;
end;

procedure TWMCustomEditor.SetUIActive(Active: Boolean);
var
  Form: TCustomForm;
begin
  try
    Form := GetParentForm(Self);
    if Form <> nil then
      if Active then
      begin
        if (Form.ActiveOleControl <> nil) and
          (Form.ActiveOleControl <> Self) then
          Form.ActiveOleControl.Perform(CM_UIDEACTIVATE, 0, 0);
        Form.ActiveOleControl := Self;
        if AllowInPlace and CanFocus then
          SetFocus;
//        if Assigned(FOnInPlaceActivate) then
//          FOnInPlaceActivate(Self); // CCR
      end
      else
      begin
        if Form.ActiveOleControl = Self then
          Form.ActiveOleControl := nil;
        if (Form.ActiveControl = Self) and AllowInPlace then
        begin
          Winapi.Windows.SetFocus(Handle);
          SelectionChange;
        end;
//        if Assigned(FOnInPlaceDeactivate) then
//          FOnInPlaceDeactivate(Self); //  CCR
      end;
  except
    Application.HandleException(Self);
  end;
end;

procedure TWMCustomEditor.SetGutters(Value: TGutters);
begin
  Gutters.Assign(Value);
end;

procedure TWMCustomEditor.SetSelLength(Value: Integer);
var
  CharRange: TCharRange;
begin
  SendGetStructMessage(Handle, EM_EXGETSEL, 0, CharRange);
  CharRange.cpMax := CharRange.cpMin + Value;
  SendStructMessage(Handle, EM_EXSETSEL, 0, CharRange);
  SendMessage(Handle, EM_SCROLLCARET, 0, 0);
end;

procedure TWMCustomEditor.SetDefAttributes(Value: TTextAttributes);
begin
  DefAttributes.Assign(Value);
end;

function TWMCustomEditor.GetPlainText: Boolean;
begin
  Result := TWMEditorStrings(Lines).PlainText;
end;

procedure TWMCustomEditor.SetPlainText(Value: Boolean);
begin
  TWMEditorStrings(Lines).PlainText := Value;
end;

procedure TWMCustomEditor.CMColorChanged(var Message: TMessage);
begin
  inherited;
  SendMessage(Handle, EM_SETBKGNDCOLOR, 0, ColorToRGB(Color))
end;

procedure TWMCustomEditor.SetEditorStrings(Value: TStrings);
begin
  FWMEditorStrings.Assign(Value);
end;

procedure TWMCustomEditor.SetSelStart(Value: Integer);
var
  CharRange: TCharRange;
begin
  CharRange.cpMin := Value;
  CharRange.cpMax := Value;
  SendStructMessage(Handle, EM_EXSETSEL, 0, CharRange);
end;

procedure TWMCustomEditor.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited;
end;

procedure TWMCustomEditor.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited;
end;

procedure TWMCustomEditor.KeyUp(var Key: Word; Shift: TShiftState);
begin
  inherited;
end;

procedure TWMCustomEditor.KeyPress(var Key: Char);
begin
  inherited;
//  Perform(WM_SETREDRAW, 0, 0);
end;

procedure TWMCustomEditor.Print(const Caption: string);
var
  Range: TFormatRange;
  LastChar, MaxLen, LogX, LogY, OldMap: Integer;
  SaveRect: TRect;
  TextLen: TGetTextLengthEx;
{$IFDEF CLR}
  Buffer: IntPtr;
{$ENDIF}
begin
{$IFNDEF CLR}
  FillChar(Range, SizeOf(TFormatRange), 0);
{$ENDIF}
  with Printer, Range do
  begin
    Title := Caption;
    BeginDoc;
    hdc := Handle;
    hdcTarget := hdc;
    LogX := GetDeviceCaps(Handle, LOGPIXELSX);
    LogY := GetDeviceCaps(Handle, LOGPIXELSY);
    if IsRectEmpty(PageRect) then
    begin
      rc.right := PageWidth * 1440 div LogX;
      rc.bottom := PageHeight * 1440 div LogY;
    end
    else begin
      rc.left := PageRect.Left * 1440 div LogX;
      rc.top := PageRect.Top * 1440 div LogY;
      rc.right := PageRect.Right * 1440 div LogX;
      rc.bottom := PageRect.Bottom * 1440 div LogY;
    end;
    rcPage := rc;
    SaveRect := rc;
    LastChar := 0;

    // retrieve number of characters in rich edit control
    TextLen.Flags := GTL_NUMCHARS;
{$IFDEF CLR}
    if Marshal.SystemDefaultCharSize = 1 then
      TextLen.CodePage := CP_ACP // Active ANSI code page
    else
      TextLen.CodePage := 1200;  // Unicode
    Buffer := Marshal.AllocHGlobal(Marshal.SizeOf(TypeOf(TGetTextLengthEx)));
    try
      Marshal.StructureToPtr(TObject(TextLen), Buffer, False);
      MaxLen := SendMessage(Self.Handle, EM_GETTEXTLENGTHEX, LPARAM(Buffer), 0);
    finally
      Marshal.FreeHGlobal(Buffer);
    end;
{$ELSE}
    TextLen.CodePage := 1200;  // Unicode
    MaxLen := SendMessage(Self.Handle, EM_GETTEXTLENGTHEX, LPARAM(@TextLen), 0);
{$ENDIF}

    chrg.cpMax := -1;
    // ensure printer DC is in text map mode
    OldMap := SetMapMode(hdc, MM_TEXT);
    SendMessage(Self.Handle, EM_FORMATRANGE, 0, 0);    // flush buffer
    try
      repeat
        rc := SaveRect;
        chrg.cpMin := LastChar;
        LastChar := SendStructMessage(Self.Handle, EM_FORMATRANGE, 1, Range);
        if (LastChar < MaxLen) and (LastChar <> -1) then
          NewPage;
      until (LastChar >= MaxLen) or (LastChar = -1);
      EndDoc;
    finally
      SendMessage(Self.Handle, EM_FORMATRANGE, 0, 0);  // flush buffer
      SetMapMode(hdc, OldMap);       // restore previous map mode
    end;
  end;
end;

var
  Painting: Boolean = False;

procedure TWMCustomEditor.WMPaint(var Message: TWMPaint);
var
  R, R1: TRect;
  L: Integer;

  I: Integer;
  LastChar: Integer;
  FirstVisibleLine, LineCount: Integer;
  FirstCharPosLine: Integer;
  LineLen, LineHeight: Integer;
  P1, P2: TPoint;
  Flags: Cardinal;
  TextRect: TRect;
begin
  if GetUpdateRect(Handle, R, True) then
  begin
//    with ClientRect do R1 := Rect(Right - 3, Top, Right, Bottom);
    with ClientRect do R1 := Rect(Right, Top, Right, Bottom);
    if IntersectRect(R, R, R1) then InvalidateRect(Handle, R1, True);
  end;
  if Painting then
    Invalidate
  else begin
    Painting := True;
    try
      inherited;
    finally
      Painting := False;
    end;
  end;

  FCanvas.Handle := Message.DC;// GetDC(Handle);
  try
    if (GutterAttributes.Visible) then
    begin

      if (GutterAttributes.DivisionVisible) then
        R := Rect(0, 0, GutterAttributes.Width - 1, ClientHeight)
      else
        R := Rect(0, 0, GutterAttributes.Width, ClientHeight);

      FCanvas.Brush.Color := GutterAttributes.Color;
      FCanvas.FillRect(R);

      if (GutterAttributes.DivisionVisible) then
      begin
        FCanvas.Pen.Color := GutterAttributes.DivisionColor;
        FCanvas.Polyline([Point(GutterAttributes.Width - 1, 0), Point(GutterAttributes.Width - 1, ClientHeight)]);
      end;

      FCanvas.Font.Assign(GutterAttributes.Font);
      Flags := DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOCLIP or DT_VCENTER or DT_LEFT;
      LineCount := SendMessage(Handle, EM_GETLINECOUNT, 0, 0);
      FirstVisibleLine := SendMessage(Handle, EM_GETFIRSTVISIBLELINE, 0, 0);
      LastChar := SendMessage(Handle, EM_FORMATRANGE, 1, 0);

      TextRect := R;
      for I := 0 to Gutters.Count - 1 do
      begin
{        if Gutters[I].CharPos < 0 then Continue;
        if Gutters[I].CharPos > LastChar then Continue; }

//        LineNumber := SendMessage(Handle, EM_EXLINEFROMCHAR, 0, Gutters[I].CharPos);
//        if LineNumber < FirstVisibleLine then Continue;
        if Gutters[I].LineNo < FirstVisibleLine then Continue;
        if Gutters[I].LineNo > LineCount - 1 then Continue;

        FirstCharPosLine := SendMessage(Handle, EM_LINEINDEX, Gutters[I].LineNo, 0);
        LineLen := SendMessage(Handle, EM_LINELENGTH, FirstCharPosLine, 0);

        SendMessage(Handle, EM_POSFROMCHAR, WParam(@P1), FirstCharPosLine);
        SendMessage(Handle, EM_POSFROMCHAR, WParam(@P2), FirstCharPosLine + LineLen + 1);

        if P1.Y >= P2.Y then
        begin
          // 마지막 라인에 내용이 없을 경우 이전 Line Height로 지정
          TextRect.Top := P1.Y + 1;
          TextRect.Bottom := P1.Y + LineHeight + 1;
        end
        else
        begin
          TextRect.Top := P1.Y + 1;
          TextRect.Bottom := P2.Y - 1;
          LineHeight := TextRect.Bottom - TextRect.Top;
        end;

        // 화면 표시영역을 벗어 날 경우 정지
        if TextRect.Top > ClientHeight then
          break;

        DrawText(FCanvas.Handle, PChar(Gutters[I].Caption), Length(Gutters[I].Caption), TextRect, Flags);
      end;
    end;

    if (LineLimitAttributes.Visible) then
    begin
      if (GutterAttributes.Visible) then
        L := GutterAttributes.Width + LineLimitAttributes.LimitWidth
      else
        L := LineLimitAttributes.LimitWidth;

      if (LineLimitAttributes.DivisionVisible) then
        R := Rect(L + 1, 0, ClientWidth, ClientHeight)
      else
        R := Rect(L, 0, ClientWidth, ClientHeight);

      FCanvas.Brush.Color := LineLimitAttributes.Color;
      FCanvas.FillRect(R);

      if (LineLimitAttributes.DivisionVisible) then
      begin
        FCanvas.Pen.Color := LineLimitAttributes.DivisionColor;
        FCanvas.Polyline([Point(L, 0), Point(L, ClientHeight - 1)]);
      end;
    end;
  finally
    FCanvas.Handle := 0;
  end;
end;

procedure TWMCustomEditor.WMSetCursor(var Message: TWMSetCursor);
var
  P: TPoint;
begin
  inherited;
  if Message.Result = 0 then
  begin
    Message.Result := 1;
    GetCursorPos(P);
    with PointToSmallPoint(P) do
      case Int64(Perform(WM_NCHITTEST, 0, MakeLong(X, Y))) of
        HTVSCROLL,
        HTHSCROLL:
          Winapi.Windows.SetCursor(Screen.Cursors[crArrow]);
        HTCLIENT:
          Winapi.Windows.SetCursor(Screen.Cursors[crIBeam]);
      end;
  end;
end;

procedure TWMCustomEditor.CMChange(var Message: TMessage);
var
  I: Integer;
  SelLine: Integer;
  FirstCharPosLine: Integer;
  LineCount, LineLen: Integer;
  CharPos: Integer;
  SaveLineNo, AddLine: Integer;
begin
exit;
//  GetParentForm(Self).Caption := IntToStr(FOldSelStart) + ' : ' + IntToStr(FOldSelLength) + ' : ' +
//                                 IntToStr(SelStart) + ' : ' + IntToStr(SelLength);
  if not (csDesigning in ComponentState) then
    if FOldText <> Text then
    begin
      LineCount := SendMessage(Handle, EM_GETLINECOUNT, 0, 0);
      if FOldLineCount < LineCount then
      begin
        if FOldSelStart < SelStart then
        begin
          SelLine := SendMessage(Handle, EM_LINEFROMCHAR, FOldSelStart, 0);
          FirstCharPosLine := SendMessage(Handle, EM_LINEINDEX, SelLine, 0);
          if FirstCharPosLine < FOldSelStart then Inc(SelLine);
        end
        else
        begin
          SelLine := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
          FirstCharPosLine := SendMessage(Handle, EM_LINEINDEX, SelLine, 0);
          if FirstCharPosLine < SelStart then Inc(SelLine);
        end;

        for I := 0 to Gutters.Count - 1 do
        begin
          if Gutters[I].LineNo >= SelLine then
          begin
            Gutters[I].LineNo := Gutters[I].LineNo + (LineCount - FOldLineCount);
//            if Gutters[I].LineNo < 0  then Gutters.Delete(I);
          end;
        end;
        FOldLineCount := LineCount;
      end
      else if FOldLineCount >= LineCount then
      begin
        SelLine := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
        LineLen := SendMessage(Handle, EM_LINELENGTH, SelStart, 0);
        if LineLen = 0 then
          for I := Gutters.Count - 1  downto 0 do
          begin
            if Gutters[I].LineNo = SelLine then
            begin
              Gutters.Delete(I);
              break;
            end;
          end;

        if FOldSelStart < SelStart then
        begin
          SelLine := SendMessage(Handle, EM_LINEFROMCHAR, FOldSelStart, 0);
          FirstCharPosLine := SendMessage(Handle, EM_LINEINDEX, SelLine, 0);
          if FirstCharPosLine < FOldSelStart then Inc(SelLine);
        end
        else
        begin
          SelLine := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
          FirstCharPosLine := SendMessage(Handle, EM_LINEINDEX, SelLine, 0);
          if FirstCharPosLine < SelStart then Inc(SelLine);
        end;

        for I := 0 to Gutters.Count - 1 do
        begin
          if Gutters[I].LineNo >= SelLine then
          begin
            Gutters[I].LineNo := Gutters[I].LineNo + (LineCount - FOldLineCount);
//            if Gutters[I].LineNo < 0  then Gutters.Delete(I);
          end;
        end;
        FOldLineCount := LineCount;
      end;
      FOldText := Text;
      FOldSelStart  := SelStart;
      FOldSelLength := SelLength;
    end;

{  if FMemStream = nil then
  begin
          FOldSelStart  := SelStart;
          FOldSelLength := SelLength;
  end; }
//          ShowMessage('2');
end;

procedure TWMCustomEditor.CNCommand(var Message: TWMCommand);
var
  PPastePos: PInteger;
begin
  inherited;
  if (Message.NotifyCode = EN_CHANGE) then
  begin
    if FPasteExecFlag then
    begin
      FPasteExecFlag := False;

      PPastePos := New(PInteger);
      PPastePos^ := SelStart;
      FPastePosStack.Push(PPastePos);
    end;

    FOldLineCount := SendMessage(Handle, EM_GETLINECOUNT, 0, 0);
    FOldText := Text;
    FOldSelStart  := SelStart;
    FOldSelLength := SelLength;
  end;
end;

procedure TWMCustomEditor.CNNotify(var Message: TWMNotifyRE);
var
  PPastePos: PInteger;
  P1: TPoint;
  SelLine, FirstCharPosLine: Integer;
  SaveSelLength: Integer;
begin
  with Message do
    case NMHdr.code of
      EN_MSGFILTER:
        with PMsgFilter(NMHdr)^ do
        begin
          if Msg = WM_KEYDOWN then
          begin
            if (GetKeyState(VK_CONTROL) < 0) then
            begin
              if (wParam in [86, 118]) then  // Ctrl+V
              begin
                if CanPaste then
                  FPasteExecFlag := True;
              end
              else if (wParam in [90, 122]) then  // Ctrl+Z
              begin
                if UndoName = unPaste then
                begin
                  if FPastePosStack.Count > 0 then
                  begin
                    PPastePos := FPastePosStack.Pop;
                    SelStart := PPastePos^;
                    Dispose(PPastePos);
                  end;
                end
                else if UndoName = unDelete then
                begin
//                  FOldSelStart := FOldSelStart -1;
//                  SelStart := FOldSelStart;
                end;
              end
              else if (wParam in [89, 121]) then  // Ctrl+Y
              begin
                if RedoName = unPaste then
                  if CanPaste then
                    FPasteExecFlag := True;
              end;
            end
            else if (GetKeyState(VK_CONTROL) >= 0) and (wParam in [VK_SPACE, VK_RETURN, 10]) then
            begin
              SaveSelLength := SelLength;
              SelLength := 0;
              SendTextMessage(Handle, EM_REPLACESEL, 1, '');
              SelLength := SaveSelLength;
            end
            else if (wParam in [VK_BACK]) then
            begin
              SelLine := SendMessage(Handle, EM_LINEFROMCHAR, SelStart, 0);
              FirstCharPosLine := SendMessage(Handle, EM_LINEINDEX, SelLine, 0);
              if FirstCharPosLine = SelStart then
              begin
                SaveSelLength := SelLength;
                SelLength := 0;
                SendTextMessage(Handle, EM_REPLACESEL, 1, '');
                SelLength := SaveSelLength;
              end;
            end;
//            else
//            if (GetKeyState(VK_CONTROL) < 0) then
//            begin
          end;

        end;
      EN_SELCHANGE:
        begin
//  ShowMessage('1');

//          if PSelChange(NMHdr).seltyp = SEL_TEXT then

//          ShowMessage(IntToStr(PSelChange(NMHdr).chrg.cpMin));
//          GetParentForm(Self).Caption := IntToStr(FOldSelStart) + ' : ' + IntToStr(FOldSelLength) + ' : ' +
//                                         IntToStr(PSelChange(NMHdr).seltyp) + ' : ' +
//                                         IntToStr(PSelChange(NMHdr).chrg.cpMin) + ' : ' + IntToStr(PSelChange(NMHdr).chrg.cpMax);
          SelectionChange;


          if (FMemStream = nil) and (FOldText = Text) then
          begin
            FOldSelStart  := PSelChange(NMHdr).chrg.cpMin;
            FOldSelLength := PSelChange(NMHdr).chrg.cpMax - PSelChange(NMHdr).chrg.cpMin;
          end;
        end;
      EN_REQUESTRESIZE:
        RequestSize(ReqSize.rc);
      EN_SAVECLIPBOARD:
        with ENSaveClipboard{$IFNDEF CLR}^{$ENDIF} do
          if not SaveClipboard(cObjectCount, cch) then
            Result := 1;
      EN_PROTECTED:
        with ENProtected.chrg do
          if not ProtectChange(cpMin, cpMax) then
            Result := 1;
//      EN_STOPNOUNDO: ShowMessage('1');
    end;
end;

function TWMCustomEditor.SaveClipboard(NumObj, NumChars: Integer): Boolean;
begin
  Result := True;
  if Assigned(OnSaveClipboard) then OnSaveClipboard(Self, NumObj, NumChars, Result);
end;

function TWMCustomEditor.ProtectChange(StartPos, EndPos: Integer): Boolean;
begin
  Result := False;
  if Assigned(OnProtectChange) then OnProtectChange(Self, StartPos, EndPos, Result);
end;

function TWMCustomEditor.GetCanRedo: Boolean;
begin
  Result := False;
  if HandleAllocated then
    Result := SendMessage(Handle, EM_CANREDO, 0, 0) <> 0;
end;

function TWMCustomEditor.GetCanPaste: Boolean;
begin
  Result := False;
  if HandleAllocated then
    Result := SendMessage(Handle, EM_CANPASTE, 0, 0) <> 0;
end;

function TWMCustomEditor.GetRedoName: TUndoName;
begin
  Result := unUnknown;
  if HandleAllocated then
    Result := TUndoName(SendMessage(Handle, EM_GETREDONAME, 0, 0));
end;

function TWMCustomEditor.GetUndoName: TUndoName;
begin
  Result := unUnknown;
  if HandleAllocated then
    Result := TUndoName(SendMessage(Handle, EM_GETUNDONAME, 0, 0));
end;

function TWMCustomEditor.GetCurLineCount: Integer;
begin
  Result := SendMessage(Handle, EM_GETLINECOUNT, 0, 0);
end;

procedure TWMCustomEditor.SelectionChange;
begin
  if Assigned(OnSelectionChange) then OnSelectionChange(Self);
end;

procedure TWMCustomEditor.RequestSize(const Rect: TRect);
begin
//    if Name = 'WMEditor2' then
//    GetParentForm(Self).Caption := IntToStr(FOldSelStart) + ' : ' + IntToStr(FOldSelLength) + ' : ' +
//                                   IntToStr(SelStart) + ' : ' + IntToStr(SelLength);
//    GetParentForm(Self).Caption := IntToStr(FOldLineCount) + ' : ' + IntToStr(SendMessage(Handle, EM_GETLINECOUNT, 0, 0));
  if Assigned(OnResizeRequest) then OnResizeRequest(Self, Rect);
  FOldLineCount := SendMessage(Handle, EM_GETLINECOUNT, 0, 0);
end;

function TWMCustomEditor.FindText(const SearchStr: string;
  StartPos, Length: Integer; Options: TSearchTypes): Integer;
var
  Find: TFindText;
  Flags: Integer;
begin
  with Find.chrg do
  begin
    cpMin := StartPos;
    cpMax := cpMin + Length;
  end;
  Flags := FR_DOWN;
  if stWholeWord in Options then
    Flags := Flags or FR_WHOLEWORD;
  if stMatchCase in Options then
    Flags := Flags or FR_MATCHCASE;
{$IFDEF CLR}
  Find.lpstrText := SearchStr;
{$ELSE}
  Find.lpstrText := PChar(SearchStr);
{$ENDIF}
  Result := SendStructMessage(Handle, EM_FINDTEXT, Flags, Find);
end;

procedure AppendConversionFormat(const Ext: string; AClass: TConversionClass);
var
{$IFDEF CLR}
  NewRec: TConversionFormat;
{$ELSE}
  NewRec: PConversionFormat;
{$ENDIF}
begin
{$IFNDEF CLR}
  New(NewRec);
{$ENDIF}
  with NewRec{$IFNDEF CLR}^{$ENDIF} do
  begin
    Extension := AnsiLowerCaseFileName(Ext);
    ConversionClass := AClass;
  end;
{$IFDEF CLR}
  ConversionFormatList.Add(TObject(NewRec));
{$ELSE}
  ConversionFormatList.Add(Pointer(NewRec));
{$ENDIF}
end;

class procedure TWMCustomEditor.RegisterConversionFormat(const AExtension: string;
  AConversionClass: TConversionClass);
begin
  AppendConversionFormat(AExtension, AConversionClass);
end;

{ TWMEditor }

class constructor TWMEditor.Create;
begin
  TCustomStyleEngine.RegisterStyleHook(TWMEditor, TWMEditorStyleHook);
end;

class destructor TWMEditor.Destroy;
begin
  TCustomStyleEngine.UnRegisterStyleHook(TWMEditor, TWMEditorStyleHook);
end;

{ TWMEditorStyleHook }

procedure TWMEditorStyleHook.EMSetBkgndColor(var Message: TMessage);
begin
  if seClient in Control.StyleElements then
  begin
    Message.LParam := ColorToRGB(StyleServices.GetStyleColor(scEdit));
    Handled := False;
  end;
end;

procedure TWMEditorStyleHook.EMSetCharFormat(var Message: TMessage);
type
  PCharFormat2 = ^TCharFormat2;
const
  TextColor: array[Boolean] of TStyleFont = (sfEditBoxTextDisabled, sfEditBoxTextNormal);
  BkColor: array[Boolean] of TStyleColor = (scEditDisabled, scEdit);
var
  Format: PCharFormat2;
begin
  Format := PCharFormat2(Message.LParam);
  if (seFont in Control.StyleElements) and (seClient in Control.StyleElements) and
     TWMCustomEditor(Control).PlainText and (Format.dwMask and CFM_COLOR = CFM_COLOR) then
  begin
    Format.crTextColor := ColorToRGB(StyleServices.GetStyleFontColor(TextColor[Control.Enabled]));
    Format.crBackColor := ColorToRGB(StyleServices.GetStyleColor(BkColor[Control.Enabled]));
    Format.dwEffects := Format.dwEffects and not CFE_AUTOCOLOR;
  end;
  Handled := False;
end;

procedure TWMEditorStyleHook.WndProc(var Message: TMessage);
begin
  // Reserved for potential updates
  inherited;
end;

{ TRichEditOleCallback }

constructor TRichEditOleCallback.Create(ARichEdit: TWMCustomEditor);
begin
  inherited Create;
  FRichEdit := ARichEdit;
end;

destructor TRichEditOleCallback.Destroy;
begin
  DestroyAccelTable;
  FFrameForm := nil;
  FDocForm := nil;
  inherited Destroy;
end;

procedure TRichEditOleCallback.AssignFrame;
begin
  if (GetParentForm(FRichEdit) <> nil) and not Assigned(FFrameForm) and
    FRichEdit.AllowInPlace then
  begin
    FDocForm := GetVCLFrameForm(ValidParentForm(FRichEdit));
    FFrameForm := FDocForm;
    if IsFormMDIChild(FDocForm.Form) then
      FFrameForm := GetVCLFrameForm(Application.MainForm);
  end;
end;

function TRichEditOleCallback.ContextSensitiveHelp(fEnterMode: BOOL): HRESULT;
begin
  Result := NoError;
end;

procedure TRichEditOleCallback.CreateAccelTable;
var
  Menu: TMainMenu;
begin
  if (FAccelTable = 0) and Assigned(FFrameForm) then
  begin
    Menu := FFrameForm.Form.Menu;
    if Menu <> nil then
      Menu.GetOle2AcceleratorTable(FAccelTable, FAccelCount, [0, 2, 4]);
  end;
end;

function TRichEditOleCallback.DeleteObject(const oleobj: IOleObject): HRESULT;
begin
  if Assigned(oleobj) then
    oleobj.Close(OLECLOSE_NOSAVE);
  Result := NoError;
end;

procedure TRichEditOleCallback.DestroyAccelTable;
begin
  if FAccelTable <> 0 then
  begin
    DestroyAcceleratorTable(FAccelTable);
    FAccelTable := 0;
    FAccelCount := 0;
  end;
end;

function TRichEditOleCallback.GetClipboardData(const chrg: TCharRange; reco: DWORD;
  out dataObj: IDataObject): HRESULT;
begin
  {If the SCODE (HRESULT) of the return value is E_NOTIMPL,
  the rich edit control creates its own clipboard object.}
  Result := E_NOTIMPL {With S_OK Copy command does not work}

{  // MSDN documentation: "If the SCODE of the return value is a failure other than
  // E_NOTIMPL, the operation fails." This seems to be incorrect: returning S_OK
  // otoh works, ie fails the operation.

  // cut commands are done as 'copy; delete'

  dataObj := nil;
  Result := E_NOTIMPL;
  case reco of
    RECO_COPY: if not (caCopy in FRichEdit.ClipboardCommands) then Result := S_OK;
    RECO_CUT: if not (caCut in FRichEdit.ClipboardCommands) then Result := S_OK;
    RECO_DRAG: ;
    RECO_DROP: ;
    RECO_PASTE: if not (caPaste in FRichEdit.ClipboardCommands) then Result := S_OK;
  end; }
end;

function TRichEditOleCallback.GetContextMenu(seltype: Word;
  const oleobj: IOleObject; const chrg: TCharRange; out Menu: HMENU): HRESULT;
begin
  Result := E_NOTIMPL;
end;

function TRichEditOleCallback.GetDragDropEffect(fDrag: BOOL; grfKeyState: DWORD;
  var dwEffect: DWORD): HRESULT;
{var
  ShiftState: TShiftState;
  DropEffects: TRichDropEffects;
  Handled: Boolean; }
begin
  {Yes}
  Result := S_OK;
  {or No}
  {pdwEffect := DROPEFFECT_NONE;}

{  try
    ShiftState := KeysToShiftState(grfKeyState);
    DropEffects := EffectsToDropEffects(dwEffect);

    if fDrag then
      // dwEffect: its content is set to the effect allowable by the rich edit control.
      Handled := FRichEdit.DoDragAllowed(ShiftState, DropEffects)
    else
      // dwEffect: the variable is set to the effect to use.
      Handled := FRichEdit.DoGetDragDropEffect(ShiftState, DropEffects);

    if Handled then
    begin
      Result := S_OK;
      dwEffect := DropEffectsToEffects(DropEffects);
    end
    else
      // let the rich edit control specify the effects of a drop operation.
      Result := E_NOTIMPL;
  except
    Result := E_UNEXPECTED;
  end; }
end;

function TRichEditOleCallback.GetInPlaceContext(out Frame: IOleInPlaceFrame; out Doc: IOleInPlaceUIWindow;
  lpFrameInfo: POleInPlaceFrameInfo): HRESULT;
begin
  AssignFrame;
  if Assigned(FFrameForm) and FRichEdit.AllowInPlace then
  begin
    Frame := FFrameForm;
    Doc := FDocForm;
    CreateAccelTable;
    with lpFrameInfo^ do
    begin
      fMDIApp := False;
      FFrameForm.GetWindow(hwndFrame);
      haccel := FAccelTable;
      cAccelEntries := FAccelCount;
    end;
    Result := S_OK;
  end
  else
    Result := E_NOTIMPL;
end;

function TRichEditOleCallback.GetNewStorage(out stg: IStorage): HRESULT;
begin
  try
    CreateStorage(stg);
    Result := S_OK;
  except
    Result := E_OUTOFMEMORY;
  end;
end;

function TRichEditOleCallback.QueryAcceptData(const dataObj: IDataObject;
  var cfFormat: TClipFormat; reco: DWORD; fReally: BOOL;
  hMetaPict: HGLOBAL): HRESULT;
var
  Handled: Boolean;
begin
    {Yes, accept data. Really the function is called very
     often with not very clear purposes and fReally=FALSE}
    Result := S_OK

{  try
    Handled := FRichEdit.DoQueryAcceptData(dataObj, cfFormat, reco, fReally, hMetaPict);

    if Handled then
      // Callback imported the data itself
      Result := S_FALSE
    else
      // Let the rich edit control check the data itself for acceptable formats.
      Result := S_OK;
  except
    Result := E_UNEXPECTED;
  end; }
end;

function TRichEditOleCallback.QueryInsertObject(const clsid: TCLSID; const stg: IStorage;
  cp: Longint): HRESULT;
begin
  Result := NoError;
end;

function TRichEditOleCallback.QueryInterface(const iid: TGUID; out Obj): HRESULT;
begin
  if GetInterface(iid, Obj) then
    Result := S_OK
  else
    Result := E_NOINTERFACE;
end;

function TRichEditOleCallback.ShowContainerUI(fShow: BOOL): HRESULT;
begin
  if not fShow then
    AssignFrame;
  if Assigned(FFrameForm) then
  begin
    if fShow then
    begin
      FFrameForm.SetMenu(0, 0, 0);
      FFrameForm.ClearBorderSpace;
      FRichEdit.SetUIActive(False);
      DestroyAccelTable;
      TForm(FFrameForm.Form).AutoScroll := FAutoScroll;
      FFrameForm := nil;
      FDocForm := nil;
    end
    else
    begin
      FAutoScroll := TForm(FFrameForm.Form).AutoScroll;
      TForm(FFrameForm.Form).AutoScroll := False;
      FRichEdit.SetUIActive(True);
    end;
    Result := S_OK;
  end
  else
    Result := E_NOTIMPL;
end;

function TRichEditOleCallback._AddRef: Longint;
begin
  Inc(FRefCount);
  Result := FRefCount;
end;

function TRichEditOleCallback._Release: Longint;
begin
  Dec(FRefCount);
  Result := FRefCount;
end;

{ TImageDataObject }

constructor TImageDataObject.Create(AGraphic: TGraphic);
begin
  inherited Create;
  FGraphic := AGraphic;
end;

function TImageDataObject.DAdvise(const FormatEtc: TFormatEtc;
  advf: Integer; const advSink: IAdviseSink;
  out dwConnection: Integer): HRESULT;
begin
  Result := OLE_E_ADVISENOTSUPPORTED;
end;

function TImageDataObject.DUnadvise(dwConnection: Integer): HRESULT;
begin
  Result := OLE_E_ADVISENOTSUPPORTED;
end;

function TImageDataObject.EnumDAdvise(
  out enumAdvise: IEnumStatData): HRESULT;
begin
  Result := OLE_E_ADVISENOTSUPPORTED;
end;

function TImageDataObject.EnumFormatEtc(dwDirection: Integer;
  out EnumFormatEtc: IEnumFormatEtc): HRESULT;
begin
  EnumFormatEtc := nil;
  Result := E_NOTIMPL;
end;

function TImageDataObject.GetCanonicalFormatEtc(const FormatEtc: TFormatEtc;
  out FormatEtcOut: TFormatEtc): HRESULT;
begin
  FormatEtcOut.ptd := nil;
  Result := E_NOTIMPL;
end;

function TImageDataObject.GetData(const FormatEtcIn: TFormatEtc;
  out Medium: TStgMedium): HRESULT;
var
  SizeMetric: TPoint;
  Buffer: Pointer;
  Length: UINT;
  DC: HDC;
  hMF: HMETAFILE;
  hMem: THandle;
  pMFP: PMetafilePict;
begin
  // Handle only MetaFile
  if (FormatEtcIn.tymed and TYMED_MFPICT) = 0 then
  begin
    Result := DV_E_FORMATETC;
    Exit;
  end;
  if FGraphic is TMetafile then //Get a Win3x-style HMETAFILE handle
    with TMetafile(FGraphic) do //from a HENHMETAFILE one.
    begin
      SizeMetric.X := MMWidth;
      SizeMetric.Y := MMHeight;
      Buffer := nil;
      Length := 0;
      DC := GetDC(0);
      try
        Length := GetWinMetaFileBits(Handle, 0, nil, MM_ANISOTROPIC, DC);
        GetMem(Buffer, Length);
        if GetWinMetaFileBits(Handle, Length, Buffer,
             MM_ANISOTROPIC, DC) = Length then
          hMF := SetMetaFileBitsEx(Length, Buffer)
        else
          hMF := 0;
      finally
        if Buffer <> nil then
          FreeMem(Buffer, Length);
        ReleaseDC(0, DC);
      end;
    end
  else
  begin
    // convert pixels to mm
    SizeMetric.X := MulDiv(FGraphic.Width,
      cHundredthMMPerInch, Screen.PixelsPerInch);
    SizeMetric.Y := MulDiv(FGraphic.Height,
      cHundredthMMPerInch, Screen.PixelsPerInch);
    // Create Metafile DC and set it up
    DC := CreateMetafile(nil);
    SetWindowOrgEx(DC, 0, 0, nil);
    SetWindowExtEx(DC, SizeMetric.X, SizeMetric.Y, nil);

    if FGraphic.ClassType = TIcon then
      DrawIconEx(DC, 0, 0, TIcon(FGraphic).Handle, SizeMetric.X, SizeMetric.Y,
        0, 0, DI_NORMAL)
    else
      with TCanvas.Create do
      try
        Handle := DC;
        StretchDraw(Rect(0, 0, SizeMetric.X, SizeMetric.Y), FGraphic);
      finally
        Free;
      end;
    hMF := CloseMetaFile(DC);
  end;
  if hMF = 0 then
  begin
    Result := E_UNEXPECTED;
    Exit;
  end;

  // Get memory handle
  hMem := GlobalAlloc(GMEM_SHARE or GMEM_MOVEABLE, SizeOf(METAFILEPICT));
  if hMem = 0 then
  begin
    DeleteMetaFile(hMF);
    Result := STG_E_MEDIUMFULL;
    Exit;
  end;
  pMFP := PMetafilePict(GlobalLock(hMem));
  pMFP^.hMF := hMF;
  pMFP^.mm := MM_ANISOTROPIC;
  pMFP^.xExt := SizeMetric.X;
  pMFP^.yExt := SizeMetric.Y;
  GlobalUnlock(hMem);

  Medium.tymed := TYMED_MFPICT;
  Medium.hGlobal := hMem;
  Medium.unkForRelease := nil;

  Result := S_OK;
end;

function TImageDataObject.GetDataHere(const FormatEtc: TFormatEtc;
  out Medium: TStgMedium): HRESULT;
begin
  Result := E_NOTIMPL;
end;

function TImageDataObject.QueryGetData(const FormatEtc: TFormatEtc): HRESULT;
begin
  Result := E_NOTIMPL;
end;

function TImageDataObject.SetData(const FormatEtc: TFormatEtc;
  var Medium: TStgMedium; fRelease: BOOL): HRESULT;
begin
  Result := E_NOTIMPL;
end;

end.
