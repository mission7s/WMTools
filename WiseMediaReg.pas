unit WiseMediaReg;

{$IFDEF VER150}
  {$WARN UNSAFE_CODE OFF}
  {$WARN UNSAFE_TYPE OFF}
  {$WARN UNSAFE_CAST OFF}
{$ENDIF}

interface
{$I WMTools.inc}

uses SysUtils, Classes, Dialogs, DesignIntf, DesignEditors, TypInfo, Forms, Controls,
  WMTools, WMControls, WMOleDrag,
  WMUtils, WMBaseFilterEditor, WMMediaTypeEditor, WMMultiLanguage,
  WMTimeLine, WMPlanner{, WMEditor};

  procedure Register;

implementation

{ TFilenameProperty }

type
  TFileNameProperty = class(TStringProperty)
  protected
    function GetFilter: WideString; virtual;
  public
    procedure Edit; override;
    function GetAttributes: TPropertyAttributes; override;
  end;

function TFileNameProperty.GetFilter: WideString;
begin
  Result := 'Windows Media 파일|*.asf;*.wmv;*.wm;*.wma;*.wmv|모든 파일(*.*)|*.*';//LoadStr(SDefaultFilter);
end;

procedure TFileNameProperty.Edit;
var
  FileOpen: TOpenDialog;
begin
  with TOpenDialog.Create(Application) do
    try
      Filename := ExtractFileName(GetValue);
      InitialDir := ExtractFilePath(GetValue);
      Filter := GetFilter;
      if Execute then SetValue(FileName);
    finally
      Free;
    end;
end;

function TFilenameProperty.GetAttributes: TPropertyAttributes;
begin
  Result := [paDialog {$IFDEF WIN32}, paRevertable {$ENDIF}];
end;

{ TCustomProfileProperty }

type
  TProfileCustomProperty = class(TStringProperty)
  protected
    function GetFilter: WideString; virtual;
  public
    procedure Edit; override;
    function GetAttributes: TPropertyAttributes; override;
  end;

function TProfileCustomProperty.GetFilter: WideString;
begin
  Result := 'Windows Media 프로필(*.prx)|*.prx|모든 파일(*.*)|*.*';//LoadStr(SDefaultFilter);
end;

procedure TProfileCustomProperty.Edit;
var
  FileOpen: TOpenDialog;
begin
  with TOpenDialog.Create(Application) do
    try
      Filename := ExtractFileName(GetValue);
      InitialDir := ExtractFilePath(GetValue);
      Filter := GetFilter;
      if Execute then SetValue(FileName);
    finally
      Free;
    end;
end;

function TProfileCustomProperty.GetAttributes: TPropertyAttributes;
begin
  Result := [paDialog {$IFDEF WIN32}, paRevertable {$ENDIF}];
end;

{ TBaseFilterProperty }
type
  TBaseFilterProperty = class(TClassProperty)
  public
    procedure Edit; override;
    function GetAttributes: TPropertyAttributes; override;
  end;

procedure TBaseFilterProperty.Edit;
var
  Dlg: TFormBaseFilter;
begin
  Dlg := TFormBaseFilter.create(Application);
  try
    Dlg.WMFilter.BaseFilter.Assign(TBaseFilter(GetOrdValue));
    if Dlg.ShowModal = mrOk then
    begin
      TBaseFilter(GetOrdValue).Assign(Dlg.WMFilter.BaseFilter);
      if (GetComponent(0) is TWMFilter) then
        IWMFilter(GetComponent(0) as TWMFilter).NotifyFilter(foRefresh);
      Modified;
    end;
  finally
    Dlg.Free;
  end;
end;

function TBaseFilterProperty.GetAttributes: TPropertyAttributes;
begin
  Result := [paDialog];
end;

{ TMediaTypeProperty }
type
  TMediaTypeProperty = class(TClassProperty)
public
  procedure Edit; override;
  function GetAttributes: TPropertyAttributes; override;
end;

procedure TMediaTypeProperty.Edit;
var
  Dlg: TFormMediaType;
begin
  Dlg := TFormMediaType.create(Application);
  try
    Dlg.MediaType.Assign(TMediaType(GetOrdValue));
    if Dlg.ShowModal = mrOk then
    begin
      TMediaType(GetOrdValue).Assign(Dlg.MediaType);
      if (GetComponent(0) is TWMSampleGrabber) then
        IWMFilter(GetComponent(0) as TWMSampleGrabber).NotifyFilter(foRefresh);
      Modified;
    end;
  finally
    Dlg.Free;
  end;
end;

function TMediaTypeProperty.GetAttributes: TPropertyAttributes;
begin
  Result := [paDialog];
end;

procedure Register;
begin
  RegisterComponents('Wise Midea Tools', [TWMFilterGraph, TWMFilter,
                                          TWMASFWriter, TWMASFTrimmer, TWMASFCutter,
                                          TWMVideoScreen, TWMVideoScreenEx2, TWMSampleGrabber, TWMTrackBar,
                                          TWMMixer, TWMAudioIn, TWMAudioOut,
                                          TWMVUMeter, TWMImageButton, TWMImageSpeedButton, TWMVolumeProgressBar,
                                          TWMMLangString, TWMMLangConvertCharset, TWMMultiLanguage,
                                          TWMTimeLine]);
  RegisterPropertyEditor(TypeInfo(WideString), TWMProfile, 'ProfileCustom', TProfileCustomProperty);
  RegisterPropertyEditor(TypeInfo(WideString), TWMASFWriter, 'FileName', TFileNameProperty);
  RegisterPropertyEditor(TypeInfo(WideString), TWMASFTrimmer, 'FileName', TFileNameProperty);
  RegisterPropertyEditor(TypeInfo(WideString), TWMASFProp, 'FileName', TFileNameProperty);
  RegisterPropertyEditor(TypeInfo(TBaseFilter), nil, '', TBaseFilterProperty);
  RegisterPropertyEditor(TypeInfo(TMediaType), nil, '', TMediaTypeProperty);

  RegisterComponents('Wise Midea Controls', [TWMTitleBar, TWMPanel, TWMThumbnail, TWMThumbnailList, TWMTestList,
                                             TWMTrayIcon, TWMHistogramGraph, TWMPlanner{, TWMEditor}, TWMScrollBox,
                                             TWMOleDrag]);
  UnlistPublishedProperty(TWMScrollBox, 'HorzScrollBar');
  UnlistPublishedProperty(TWMScrollBox, 'VertScrollBar');
end;

end.
