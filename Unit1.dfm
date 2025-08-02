object Form1: TForm1
  Left = 192
  Top = 114
  Width = 952
  Height = 656
  Caption = 'Form1'
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  PixelsPerInch = 96
  TextHeight = 13
  object Button1: TButton
    Left = 248
    Top = 464
    Width = 75
    Height = 25
    Caption = 'Button1'
    TabOrder = 0
    OnClick = Button1Click
  end
  object Button2: TButton
    Left = 336
    Top = 464
    Width = 75
    Height = 25
    Caption = 'Button2'
    TabOrder = 1
    OnClick = Button2Click
  end
  object Button3: TButton
    Left = 432
    Top = 464
    Width = 75
    Height = 25
    Caption = 'Button3'
    TabOrder = 2
    OnClick = Button3Click
  end
  object Button4: TButton
    Left = 520
    Top = 464
    Width = 75
    Height = 25
    Caption = 'Button4'
    TabOrder = 3
    OnClick = Button4Click
  end
  object WMVideoScreenEx21: TWMVideoScreenEx2
    Left = 264
    Top = 88
    Width = 409
    Height = 329
    AspectRatio = rmLetterBox
    AutoHideCursor = 0
    DigitalZoom = 0
    FilterGraph = WMFilterGraph1
    ColorControl.Brightness = 750
    ColorControl.Contrast = 10000
    ColorControl.Hue = 0
    ColorControl.Saturation = 10000
    ColorControl.Sharpness = 5
    ColorControl.Gamma = 1
    ColorControl.ColorEnable = True
    NoScreenSaver = False
    Color = clBlack
  end
  object Button5: TButton
    Left = 608
    Top = 464
    Width = 75
    Height = 25
    Caption = 'Button5'
    TabOrder = 5
    OnClick = Button5Click
  end
  object Button6: TButton
    Left = 696
    Top = 464
    Width = 75
    Height = 25
    Caption = 'Button6'
    TabOrder = 6
    OnClick = Button6Click
  end
  object WMFilterGraph1: TWMFilterGraph
    GraphEdit = False
    LinearVolume = True
    Left = 96
    Top = 88
  end
end
