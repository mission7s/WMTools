unit WMOleDrag;

interface

uses
  Windows, SysUtils, ActiveX, ShellAPI, ShlObj, Classes, Clipbrd;

type
  TDropTarget = class;
  TDropSource = class;

  TDragType = (dtCopy, dtMove, dtLink);
  TDragTypes = Set of TDragType;
  TDragResult = (drDropCopy, drDropMove, drDropLink, drCancel, drOutMemory, drUnknown);
  TDragFileEvent = procedure(Sender: TObject; Files: TStrings) of object;
  TSourceDropEvent = procedure(Sender: TObject; DragType: TDragType; var ContinueDrop: Boolean) of object;
  TSourceFeedbackEvent = procedure(Sender: TObject; Effect: LongInt; var UseDefaultCursors: Boolean) of object;

  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]

  { TWMOleDrag }
  TWMOleDrag = class(TComponent)
  private
    FEnabled: Boolean;
    FAllExt: Boolean;
    FDragTypes: TDragTypes;
    FFilter: TStrings;
    FHandleList: TList;
    FDragEnterFile: TDragFileEvent;
    FDragOverFile: TDragFileEvent;
    FDragLeaveFile: TNotifyEvent;
    FDragDropFile: TDragFileEvent;
    FSourceFiles: TStrings;
    FSourceFeedBackEvent: TSourceFeedBackEvent;
    FSourceDropEvent: TSourceDropEvent;
    procedure SetFilter(Strings: TStrings);
    procedure SetSourceFiles(Value: TStrings);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function CopyToClipboard: Boolean;
    function CutToClipboard: Boolean;
    function DragExecute: TDragResult;
    procedure RegisterHandle(Handle: THandle);
  published
    property AllExt: Boolean read FAllExt write FAllExt;
    property Enabled: Boolean read FEnabled write FEnabled default True;
    property Filter: TStrings read FFilter write SetFilter;
    property SourceDragTypes: TDragTypes read FDragTypes write FDragTypes;
    property SourceFiles: TStrings read FSourceFiles write SetSourceFiles;
    property OnDragEnterFile: TDragFileEvent read FDragEnterFile write FDragEnterFile;
    property OnDragOverFile: TDragFileEvent read FDragOverFile write FDragOverFile;
    property OnDragLeaveFile: TNotifyEvent read FDragLeaveFile write FDragLeaveFile;
    property OnDragDropFile: TDragFileEvent read FDragDropFile write FDragDropFile;
    property OnSourceFeedback: TSourceFeedbackEvent read FSourceFeedBackEvent write FSourceFeedBackEvent;
    property OnSourceDrop: TSourceDropEvent read FSourceDropEvent write FSourceDropEvent;
  end;

  { TDropTarget }

  TDropTarget = class(TInterfacedObject, IDropTarget)
  private
    FOwner: TWMOleDrag;
    FOK: Boolean;
    FDragFiles: TStringList;
    function CheckFilter(const FileName: String): Boolean;
  protected
   {IDropTarget}
    function DragEnter(const DataObj: IDataObject; grfKeyState: Longint; pt: TPoint; var dwEffect: Longint): HResult; stdcall;
    function DragOver(grfKeyState: Longint; pt: TPoint; var dwEffect: Longint): HResult; stdcall;
    function DragLeave: HResult; stdcall;
    function Drop(const DataObj: IDataObject; grfKeyState: Longint; pt: TPoint; var dwEffect: Longint): HResult; stdcall;
   {TDropTarget}
    procedure Checking(const DataObj: IDataObject);
  public
    constructor Create(AOwner: TWMOleDrag);
    destructor Destroy; override;
  end;

  { TEnumFormatEtc }

  PFormatList = ^TFormatList;
  TFormatList = array[0..255] of TFormatEtc;

  TEnumFormatEtc = class(TInterfacedObject, IEnumFormatEtc)
  private
    FFormatList: PFormatList;
    FFormatCount: Integer;
    FIndex: Integer;
  public
    constructor Create(FormatList: PFormatList; FormatCount, Index: Integer);
   {IEnumFormatEtc}
    function Next(Celt: LongInt; out Elt; PCeltFetched: PLongInt): HRESULT; stdcall;
    function Skip(Celt: Integer): HRESULT; stdcall;
    function Reset: HRESULT; stdcall;
    function Clone(out Enum: IEnumFormatEtc): HRESULT; stdcall;
  end;

  { TDropSource }

  TDropSource = class(TInterfacedObject, IDropSource, IDataObject)
  private
    FOwner: TWMOleDrag;
    FDataFormats: array[0..19] of TFormatEtc;
    FDataFormatsCount: Integer;
    FFeedbackEffect: Integer;
  protected
   {IDropSource}
    function QueryContinueDrag(EscapePressed: BOOL; grfKeyState: Integer): HRESULT; stdcall;
    function GiveFeedback(dwEffect: Integer): HRESULT; stdcall;
   {IDataObject}
    function GetData(const FormatEtcIn: TFormatEtc; out Medium: TStgMedium):HRESULT; stdcall;
    function GetDataHere(const FormatEtc: TFormatEtc; out Medium: TStgMedium):HRESULT; stdcall;
    function QueryGetData(const FormatEtc: TFormatEtc): HRESULT; stdcall;
    function GetCanonicalFormatEtc(const FormatEtc: TFormatEtc; out FormatEtcout: TFormatEtc): HRESULT; stdcall;
    function SetData(const FormatEtc: TFormatEtc; var Medium: TStgMedium; Release: Bool): HRESULT; stdcall;
    function EnumFormatEtc(dwDirection: Integer; out EnumFormatEtc: IEnumFormatEtc): HRESULT; stdcall;
    function dAdvise(const FormatEtc: TFormatEtc; advf: Integer; const advsink: IAdviseSink; out dwConnection: Integer): HRESULT; stdcall;
    function dUnadvise(dwConnection: Integer): HRESULT; stdcall;
    function EnumdAdvise(out EnumAdvise: IEnumStatData): HRESULT; stdcall;
   {TDropSource}
    procedure AddFormatEtc(cfFmt: TClipFormat; pt: PDVTargetDevice; dwAsp, lInd, tym: Longint); virtual;
    function ToClipboard(Effect: Integer): Boolean;
    function IsToClipboard: Boolean; virtual;
  public
    constructor Create(AOwner: TWMOleDrag);
    function DragExecute: TDragResult;
  end;

implementation

var
  CF_FILENAMEMAP: UINT;
  CF_FILENAMEMAPW: UINT;
  CF_IDLIST: UINT;
  CF_PREFERREDDROPEFFECT: UINT;
  CF_URL: UINT;
  ShellMalloc: IMalloc;

{ TWMOleDrag }

constructor TWMOleDrag.Create(AOwner: TComponent);
begin
  inherited Create( AOwner );

  FEnabled := True;
  FHandleList := TList.Create;
  FFilter := TStringList.Create;

  SourceDragTypes := [dtCopy];
  FSourceFiles := TStringList.Create;
  TStringList(FSourceFiles).Duplicates := dupIgnore;
end;

destructor TWMOleDrag.Destroy;
var
  i: Integer;
begin
  if FHandleList.Count > 0 then
   for i := 0 to FHandleList.Count-1 do
    RevokeDragDrop( Integer( FHandleList.Items[ i ] )  );
  FHandleList.Free;
  FFilter.Free;
  FSourceFiles.Free;

  inherited Destroy;
end;

function TWMOleDrag.CopyToClipboard: Boolean;
begin
  with TDropSource.Create( Self ) do
   try
     Result := ToClipboard( DROPEFFECT_COPY );
   finally
     Free;
   end;
end;

function TWMOleDrag.CutToClipboard: Boolean;
begin
  with TDropSource.Create( Self ) do
   try
     Result := ToClipboard( DROPEFFECT_MOVE );
   finally
     Free;
   end;
end;

function TWMOleDrag.DragExecute: TDragResult;
begin
  with TDropSource.Create( Self ) do Result := DragExecute;
end;

procedure TWMOleDrag.RegisterHandle(Handle: THandle);
var
  DropTarget: TDropTarget;
begin
  if FHandleList.IndexOf( @Handle ) < 0 then FHandleList.Add( @Handle );

  DropTarget := TDropTarget.Create( Self );
  RegisterExpectedMemoryLeak(DropTarget);

  CoLockObjectExternal( DropTarget, True, False );
  RegisterDragDrop( Handle, IDropTarget( DropTarget ) );
end;

procedure TWMOleDrag.SetFilter(Strings: TStrings);
var
  i: Integer;
begin
  FFilter.Clear;
  if Strings.Count > 0 then
   for i := 0 to Strings.Count-1 do
    if Strings.Strings[ i ] <> '' then
     FFilter.Add( UpperCase( Strings.Strings[ i ] ) );
end;

procedure TWMOleDrag.SetSourceFiles(Value: TStrings);
begin
  FSourceFiles.Assign( Value );
end;

{ TDropTarget }

constructor TDropTarget.Create(AOwner: TWMOleDrag);
begin
  inherited Create;
  FOwner := AOwner;
  FDragFiles := TStringList.Create;
  RegisterExpectedMemoryLeak(FDragFiles);

  FOK := False;
end;

destructor TDropTarget.Destroy;
begin
  FDragFiles.Free;
  inherited Destroy;
end;

function TDropTarget.DragEnter(const DataObj: IDataObject; grfKeyState: Longint; pt: TPoint; var dwEffect: Longint): HResult;
begin
  Result := S_FALSE;
  if not FOwner.Enabled then Exit;
  Checking( DataObj );
  if FOK then
   begin
     if Assigned( FOwner.FDragEnterFile ) then FOwner.FDragEnterFile( FOwner, FDragFiles );
     dwEffect := DROPEFFECT_COPY or DROPEFFECT_MOVE or DROPEFFECT_LINK;
     Result := S_OK;
   end;
end;

function TDropTarget.DragOver(grfKeyState: Longint; pt: TPoint; var dwEffect: Longint): HResult;
begin
  Result := S_FALSE;
  if not FOwner.Enabled then Exit;
  if FOK then
   begin
     if Assigned( FOwner.FDragOverFile ) then FOwner.FDragOverFile( FOwner, FDragFiles );
     dwEffect := DROPEFFECT_COPY or DROPEFFECT_MOVE or DROPEFFECT_LINK;
     Result := S_OK;
   end;
end;

function TDropTarget.DragLeave: HResult;
begin
  FOK := False;
  Result := S_OK;
  if not FOwner.Enabled then Exit;
  if Assigned( FOwner.FDragLeaveFile ) then FOwner.FDragLeaveFile( FOwner );
end;

function TDropTarget.Drop(const DataObj: IDataObject; grfKeyState: Longint; pt: TPoint; var dwEffect: Longint): HResult;
begin
  Result := S_FALSE;
  if not FOwner.Enabled then Exit;
  Checking( DataObj );
  if FOK then
   begin
     dwEffect := DROPEFFECT_COPY or DROPEFFECT_MOVE or DROPEFFECT_LINK;
     Result := S_OK;
     if Assigned( FOwner.FDragDropFile ) then FOwner.FDragDropFile( FOwner, FDragFiles );
   end;
end;

function TDropTarget.CheckFilter(const FileName: String): Boolean;
var
  i: Integer;
begin
  Result := False;
  if FOwner.FAllExt then
   begin
     Result := True;
     Exit;
   end
  else
  if FOwner.FFilter.Count > 0 then
   begin
     for i := 0 to FOwner.FFilter.Count-1 do
      if ExtractFileExt( FileName ) = '.' + FOwner.FFilter.Strings[ i ] then
       begin
         Result := True;
         Exit;
       end;
   end;
end;

procedure TDropTarget.Checking(const DataObj: IDataObject);
var
  Etc: TFormatETC;
  Med: TSTGMedium;
  Res: Integer;
  FileDropped: array [0..MAX_PATH-1] of Char;
  Count, i : Integer;
  S: String;
begin
  FOK := False;

  FDragFiles.Clear;

  Etc.cfFormat := CF_HDROP;
  Etc.ptd := nil;
  Etc.dwAspect := DVASPECT_CONTENT;
  Etc.lIndex := -1;
  Etc.Tymed := TYMED_HGLOBAL;

  Res := DataObj.GetData(Etc, Med);
  if Res = S_OK then
   begin
     Count := DragQueryFile(HDROP(Med.HGlobal), $FFFFFFFF, nil, 0);

     for i := 0 to Count-1 do
      begin
        DragQueryFile(HDROP(Med.HGlobal), i, FileDropped, SizeOf(FileDropped));
        S := StrPas( FileDropped );
        if CheckFilter( UpperCase( S ) ) then
         begin
           FOK := True;
           FDragFiles.Add( S );
         end;
      end;
   end;


  Etc.cfFormat := CF_URL;
  Etc.ptd := nil;
  Etc.dwAspect := DVASPECT_CONTENT;
  Etc.lIndex := -1;
  Etc.Tymed := TYMED_HGLOBAL;

  Res := DataObj.GetData(Etc, Med);
  if Res = S_OK then
   begin
     S := PChar( GlobalLock( Med.hGlobal ) );
     FOK:= FOK or ( S <> '' );

     if S <> '' then
      FDragFiles.Add( S );
   end;
end;

function GetSizeOfPidl(pidl: PItemIDList): Integer;
var
  i: Integer;
begin
  Result := SizeOf(Word);
  repeat
    i := pSHItemID(pidl)^.cb;
    Inc(Result,i);
    Inc(NativeInt(pidl),i);
  until i = 0;
end;

function GetSubPidl(Folder: IShellFolder; Sub: TFilename): PItemIDList;
var
  Dummy1, Dummy2: ULONG;
  OleFile: array[0..MAX_PATH] of WideChar;
begin
  Result := nil;
  try
    StringToWideChar( Sub, OleFile, MAX_PATH );
    Folder.ParseDisplayName( 0, nil, OleFile, Dummy1, Result, Dummy2 );
  except
  end;
end;

function GetFullPIDLFromPath(Path: TFileName): PItemIDList;
var
  DeskTopFolder: IShellFolder;
  OlePath: array[0..MAX_PATH] of WideChar;
  Dummy1, Dummy2: ULONG;
begin
  Result := nil;
  StringToWideChar( Path, OlePath, MAX_PATH );
  try
    if SHGetDesktopFolder( DeskTopFolder ) = NOERROR then
     DesktopFolder.ParseDisplayName( 0, nil, OlePath, Dummy1, Result, Dummy2 );
  except
  end;
end;

function GetShellFolderOfPath(FolderPath: TFileName): IShellFolder;
var
  DeskTopFolder: IShellFolder;
  PathPidl: PItemIDList;
  OlePath: array[0..MAX_PATH] of WideChar;
  Dummy, pdwAttributes: ULONG;
begin
  Result := nil;
  StringToWideChar( FolderPath, OlePath, MAX_PATH );
  pdwAttributes := SFGAO_FOLDER;
  try
    if not ( SHGetDesktopFolder( DeskTopFolder ) = NOERROR ) then Exit;
    if ( DesktopFolder.ParseDisplayName( 0, nil, OlePath, Dummy, PathPidl, pdwAttributes ) = NOERROR ) and
       ( pdwAttributes and SFGAO_FOLDER <> 0 ) then
     DesktopFolder.BindToObject( PathPidl, nil, IID_IShellFolder, Pointer( Result ) );
    ShellMalloc.Free( PathPidl );
  except
  end;
end;

type
  POffsets = ^TOffsets;
  TOffsets = array[0..$FFFF] of UINT;

function ConvertFilesToShellIDList(const Path: String; Files: TStrings): HGlobal;
var
  ShellFolder: IShellFolder;
  PathPidl, pidl: PItemIDList;
  Ida: PIDA;
  pOffset: POffsets;
  ptrByte: ^Byte;
  i, PathPidlSize, IdaSize, PreviousPidlSize: Integer;
begin
  Result := 0;
  ShellFolder := GetShellFolderOfPath( Path );
  if ShellFolder = nil then Exit;
  IdaSize := ( Files.Count + 2 ) * SizeOf(UINT);

  PathPidl := GetFullPIDLFromPath( Path );
  if PathPidl = nil then Exit;
  PathPidlSize := GetSizeOfPidl( PathPidl );

  IdaSize := IdaSize + PathPidlSize;
  for i := 0 to Files.Count-1 do
   begin
     pidl := GetSubPidl( ShellFolder,Files[i] );
     IdaSize := IdaSize + GetSizeOfPidl( Pidl );
     ShellMalloc.Free( pidl );
   end;

  Result := GlobalAlloc( GMEM_SHARE or GMEM_ZEROINIT, IdaSize );
  if Result = 0 then
   begin
     ShellMalloc.Free( PathPidl );
     Exit;
   end;

  Ida := GlobalLock( Result );
  try
    FillChar( Ida^, IdaSize, 0 );

    Ida^.cidl := Files.Count;
    pOffset := @(Ida^.aoffset);
    pOffset^[0] := ( Files.Count + 2) * SizeOf(UINT);

    ptrByte := Pointer( Ida );
    Inc( ptrByte,pOffset^[0] );
    Move( PathPidl^, ptrByte^, PathPidlSize );
    ShellMalloc.Free( PathPidl );

    PreviousPidlSize := PathPidlSize;
    for i := 1 to Files.Count do
     begin
       pidl := GetSubPidl( ShellFolder, Files[i-1] );
       pOffset^[i] := pOffset^[i-1] + UINT(PreviousPidlSize);
       PreviousPidlSize := GetSizeOfPidl( Pidl );

       ptrByte := Pointer( Ida );
       inc(ptrByte,pOffset^[i]);
       Move( Pidl^, ptrByte^, PreviousPidlSize );
      
       ShellMalloc.Free( pidl );
     end;
  finally
    GlobalUnLock( Result );
  end;
end;

{ TEnumFormatEtc }

constructor TEnumFormatEtc.Create(FormatList: PFormatList; FormatCount, Index: Integer);
begin
  inherited Create;
  FFormatList := FormatList;
  FFormatCount := FormatCount;
  FIndex := Index;
end;

function TEnumFormatEtc.Next(Celt: LongInt; out Elt; PCeltFetched: PLongInt): HRESULT;
var
  i: Integer;
begin
  i := 0;
  while ( i < Celt ) and ( FIndex < FFormatCount ) do
   begin
     TFormatList( Elt )[i] := FFormatList[FIndex];
     Inc( FIndex );
     Inc( i );
   end;

  if PCeltFetched <> nil then PCeltFetched^ := i;
  if i = Celt then Result := S_OK else Result := S_FALSE;
end;

function TEnumFormatEtc.Skip(Celt: Integer): HRESULT;
begin
  if Celt <= FFormatCount - FIndex then
   begin
     FIndex := FIndex + Celt;
     Result := S_OK;
   end
  else
   begin
     FIndex := FFormatCount;
     Result := S_FALSE;
   end;
end;

function TEnumFormatEtc.Reset: HRESULT;
begin
  FIndex := 0;
  Result := S_OK;
end;

function TEnumFormatEtc.Clone(out Enum: IEnumFormatEtc): HRESULT;
begin
  Enum := TEnumFormatEtc.Create( FFormatList, FFormatCount, FIndex );
  Result := S_OK;
end;

{ TDropSource }

constructor TDropSource.Create(AOwner: TWMOleDrag);
procedure AddFmtEtc( cfFmt: TClipFormat );
  begin
    AddFormatEtc( cfFmt, nil, DVASPECT_CONTENT, -1, TYMED_HGLOBAL );
  end;
begin
  inherited Create;

  FOwner := AOwner;
  FDataFormatsCount := 0;
  AddFmtEtc( CF_HDROP );
  AddFmtEtc( CF_IDLIST );
  AddFmtEtc( CF_PREFERREDDROPEFFECT );
  AddFmtEtc( CF_FILENAMEMAP );
  AddFmtEtc( CF_FILENAMEMAPW );
end;

function TDropSource.QueryContinueDrag(EscapePressed: BOOL; grfKeyState: Integer): HRESULT; stdcall;
var
  ContinueDrop: Boolean;
  DragType: TDragType;
begin
  if EscapePressed then
   begin
     Result := DRAGDROP_S_CANCEL;
   end
  else
  if ( grfKeyState and ( MK_LBUTTON or MK_RBUTTON ) = 0 ) then
   begin
     ContinueDrop := True;
     DragType := dtCopy;
     if (FFeedbackEffect and DROPEFFECT_COPY <> 0) then DragType := dtCopy else
     if (FFeedbackEffect and DROPEFFECT_MOVE <> 0) then DragType := dtMove else
     if (FFeedbackEffect and DROPEFFECT_LINK <> 0) then DragType := dtLink
     else ContinueDrop := False;

     if not ( DragType in FOwner.SourceDragTypes ) then ContinueDrop := False;

     if ContinueDrop and Assigned( FOwner.OnSourceDrop ) then
      FOwner.OnSourceDrop( FOwner, Dragtype, ContinueDrop );

     if ContinueDrop then Result := DRAGDROP_S_DROP
                     else Result := DRAGDROP_S_CANCEL;
   end
  else
   Result := NOERROR;
end;

function TDropSource.GiveFeedback(dwEffect: Integer): HRESULT; stdcall;
var
  UseDefaultCursors: Boolean;
begin
  UseDefaultCursors := True;
  FFeedbackEffect := dwEffect;

  if Assigned( FOwner.OnSourceFeedback ) then
   FOwner.OnSourceFeedback( FOwner, dwEffect, UseDefaultCursors );

  if UseDefaultCursors then Result := DRAGDROP_S_USEDEFAULTCURSORS
                       else Result := S_OK;
end;

function TDropSource.GetData(const FormatEtcIn: TFormatEtc; out Medium: TStgMedium):HRESULT; stdcall;
var
  i: Integer;
  DropFiles: pDropFiles;
  pFile: PChar;
  DropEffect: ^DWORD;
  StrLength: Integer;
  Filenames: TStringList;
begin

  Medium.tymed := 0;
  Medium.UnkForRelease := nil;
  Medium.hGlobal := 0;

  if FOwner.FSourceFiles.Count = 0 then
   begin
     Result := E_UNEXPECTED;
   end
  else
  if ( FormatEtcIn.dwAspect = DVASPECT_CONTENT ) and
     ( FormatEtcIn.tymed and TYMED_HGLOBAL <> 0 ) then
   begin

     if FormatEtcIn.cfFormat = CF_HDROP then
      begin

        StrLength := 0;
        for i := 0 to FOwner.FSourceFiles.Count - 1 do
         Inc( StrLength, Length( FOwner.FSourceFiles[i] ) + 1 );
        Medium.hGlobal := GlobalAlloc( GMEM_SHARE or GMEM_ZEROINIT, SizeOf( TDropFiles ) + StrLength + 1 );

        if Medium.hGlobal = 0 then Result := E_OUTOFMEMORY
        else
        begin
          Medium.tymed := TYMED_HGLOBAL;
          DropFiles := GlobalLock( Medium.hGlobal );
          try
            DropFiles^.pFiles := SizeOf( TDropFiles );
            DropFiles^.fwide := False;
            NativeInt(pFile) := NativeInt( DropFiles ) + SizeOf( TDropFiles );
            for i := 0 to FOwner.FSourceFiles.Count - 1 do
             begin
               StrPCopy( pFile, FOwner.FSourceFiles[i] );
               Inc( pFile, Length( FOwner.FSourceFiles[i] ) + 1 );
             end;
            pFile^ := #0;
          finally
            GlobalUnlock( Medium.hGlobal );
          end;
          Result := S_OK;
        end;

      end
     else
     if FormatEtcIn.cfFormat = CF_IDLIST then
      begin

        Filenames := TStringList.create;
        try
          for i := 0 to FOwner.FSourceFiles.Count - 1 do
           Filenames.Add( ExtractFilename( FOwner.FSourceFiles[i] ) );

          Medium.tymed := TYMED_HGLOBAL;
          Medium.hGlobal := ConvertFilesToShellIDList( ExtractFilePath( FOwner.FSourceFiles[0] ), Filenames );
          if Medium.hGlobal = 0 then Result := E_OUTOFMEMORY
                                else Result := S_OK;
        finally
          Filenames.free;
        end;

      end
     else
     if FormatEtcIn.cfFormat = CF_PREFERREDDROPEFFECT then
      begin

        Medium.tymed := TYMED_HGLOBAL;
        Medium.hGlobal := GlobalAlloc( GMEM_SHARE or GMEM_ZEROINIT, SizeOf( DWORD ) );
        if Medium.hGlobal = 0 then Result := E_OUTOFMEMORY
        else
         begin
           DropEffect := GlobalLock( Medium.hGlobal );
           try
             DropEffect^ := DWord( FFeedbackEffect );
           finally
             GlobalUnLock( Medium.hGlobal );
           end;
           Result := S_OK;
         end;

      end
     else
      begin
        Result := DV_E_FORMATETC;
      end;

   end
  else
   begin
     Result := DV_E_FORMATETC;
   end;
end;

function TDropSource.GetDataHere(const FormatEtc: TFormatEtc; out Medium: TStgMedium):HRESULT; stdcall;
begin
  Result := E_NOTIMPL;
end;

function TDropSource.QueryGetData(const FormatEtc: TFormatEtc): HRESULT; stdcall;
var
  i: Integer;
begin
  Result := S_OK;
  for i := 0 to FDataFormatsCount-1 do
   with FDataFormats[i] do
    if ( FormatEtc.cfFormat = cfFormat ) and
       ( FormatEtc.dwAspect = dwAspect ) and
       ( FormatEtc.tymed and tymed <> 0 ) then Exit;
  Result := E_FAIL;
end;

function TDropSource.GetCanonicalFormatEtc(const FormatEtc: TFormatEtc; out FormatEtcout: TFormatEtc): HRESULT;
begin
  Result := DATA_S_SAMEFORMATETC;
end;

function TDropSource.SetData(const FormatEtc: TFormatEtc; var Medium: TStgMedium; Release: Bool): HRESULT;
begin
  Result := E_NOTIMPL;
end;

function TDropSource.EnumFormatEtc(dwDirection: Integer; out EnumFormatEtc:IEnumFormatEtc): HRESULT; stdcall;
begin
  if dwDirection = DATADIR_GET then
  begin
    EnumFormatEtc := TEnumFormatEtc.Create( @FDataFormats, FDataFormatsCount, 0 );
    Result := S_OK;
  end
  else
  if dwDirection = DATADIR_SET then
   begin
     Result := E_NOTIMPL;
   end
  else
   Result := E_INVALIDARG;
end;

function TDropSource.DAdvise(const FormatEtc: TFormatEtc; advf: Integer; const advSink: IAdviseSink; out dwConnection: Integer): HRESULT;
begin
  Result := OLE_E_ADVISENOTSUPPORTED;
end;

function TDropSource.DUnadvise(dwConnection: Integer): HRESULT;
begin
  Result := OLE_E_ADVISENOTSUPPORTED;
end;

function TDropSource.EnumDAdvise(out EnumAdvise: IEnumStatData): HRESULT;
begin
  Result := OLE_E_ADVISENOTSUPPORTED;
end;

procedure TDropSource.AddFormatEtc(cfFmt: TClipFormat; pt: PDVTargetDevice; dwAsp, lInd, tym: LongInt);
begin
  if FDataFormatsCount = 20 then Exit;
  
  with FDataFormats[FDataFormatsCount] do
   begin
     cfFormat := cfFmt;
     ptd := pt;
     dwAspect := dwAsp;
     lIndex := lInd;
     tymed := tym;
  end;
  Inc( FDataFormatsCount );
end;

function TDropSource.ToClipboard(Effect: Integer): Boolean;
var
  FormatEtc: TFormatEtc;
  Medium: TStgMedium;
begin
  Clipboard.Open;
  try
    Result := IsToClipboard;
    if not Result then Exit;

    FFeedbackEffect := Effect;
    FormatEtc.cfFormat := CF_PREFERREDDROPEFFECT;
    FormatEtc.dwAspect := DVASPECT_CONTENT;
    FormatEtc.tymed := TYMED_HGLOBAL;

    if GetData( FormatEtc, Medium ) = S_OK then Clipboard.SetAsHandle( CF_PREFERREDDROPEFFECT, Medium.hGlobal )
                                           else Result := False;
  finally
    Clipboard.Close;
  end;
end;

function TDropSource.IsToClipboard: Boolean;
var
  FormatEtcIn: TFormatEtc;
  Medium: TStgMedium;
begin
  FormatEtcIn.cfFormat := CF_HDROP;
  FormatEtcIn.dwAspect := DVASPECT_CONTENT;
  FormatEtcIn.tymed := TYMED_HGLOBAL;
  if FOwner.SourceFiles.Count = 0 then
   begin
     Result := False;
   end
  else
  if GetData( FormatEtcIn, Medium ) = S_OK then
   begin
     Clipboard.SetAsHandle( CF_HDROP, Medium.hGlobal );
     Result := True;
   end
  else
   begin
     Result := False;
   end;
end;

function TDropSource.DragExecute: TDragResult;
var
  okEffect, Effect: LongInt;
begin
  Result := drUnknown;

  if FOwner.SourceFiles.Count > 0 then
   begin
     okEffect := DROPEFFECT_NONE;
     if dtCopy in FOwner.FDragTypes then okEffect := okEffect or DROPEFFECT_COPY;
     if dtMove in FOwner.FDragTypes then okEffect := okEffect or DROPEFFECT_MOVE;
     if dtLink in FOwner.FDragTypes then okEffect := okEffect or DROPEFFECT_LINK;

     case DoDragDrop( Self as IDataObject, Self as IDropSource, okEffect, Effect ) of
     DRAGDROP_S_CANCEL: begin
                          Result := drCancel;
                        end;
     DRAGDROP_S_DROP  : begin
                          if okEffect and Effect <> 0 then
                           begin
                             if Effect and DROPEFFECT_COPY <> 0 then Result := drDropCopy else
                             if Effect and DROPEFFECT_MOVE <> 0 then Result := drDropMove
                             else Result := drDropLink;
                           end
                          else
                           begin
                             Result := drCancel;
                           end;
                         end;
     E_OUTOFMEMORY    : Result := drOutMemory;
     end;
   end;
end;

initialization
begin
  OleInitialize( nil );
  CF_IDLIST := RegisterClipboardFormat( CFSTR_SHELLIDLIST );
  CF_PREFERREDDROPEFFECT := RegisterClipboardFormat( CFSTR_PREFERREDDROPEFFECT );
  CF_FILENAMEMAP := RegisterClipboardFormat( CFSTR_FILENAMEMAPA );
  CF_FILENAMEMAPW := RegisterClipboardFormat( CFSTR_FILENAMEMAPW );
  CF_URL := RegisterClipboardFormat( 'UniformResourceLocator' );
  ShGetMalloc( ShellMalloc );
end;

finalization
begin
  OleUninitialize;
end;

end.
