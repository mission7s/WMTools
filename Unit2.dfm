object frmChangeSchedule: TfrmChangeSchedule
  Left = 406
  Top = 256
  BorderStyle = bsDialog
  Caption = 'frmChangeSchedule'
  ClientHeight = 158
  ClientWidth = 385
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = #47569#51008' '#44256#46357
  Font.Style = []
  OldCreateOrder = False
  PixelsPerInch = 96
  TextHeight = 15
  object Label1: TLabel
    Left = 24
    Top = 16
    Width = 195
    Height = 15
    Caption = #49440#53469#54620' '#49828#52992#51460#51008' '#48152#48373' '#49828#52992#51460#51077#45768#45796'.'
  end
  object rbChangeOnly: TRadioButton
    Left = 24
    Top = 56
    Width = 305
    Height = 17
    Caption = #49440#53469#54620' '#49828#52992#51460#47564' '#48320#44221#54633#45768#45796'.'
    Checked = True
    TabOrder = 0
    TabStop = True
  end
  object rbChangeAfter: TRadioButton
    Left = 24
    Top = 80
    Width = 305
    Height = 17
    Caption = #49440#53469#54620' '#49828#52992#51460' '#51060#54980#51032' '#47784#46304' '#48152#48373#51068#51221#51012' '#48320#44221#54633#45768#45796'.'
    TabOrder = 1
  end
  object btnConfirm: TButton
    Left = 224
    Top = 120
    Width = 75
    Height = 25
    Caption = #54869#51064
    Default = True
    ModalResult = 1
    TabOrder = 2
  end
  object btnCancel: TButton
    Left = 304
    Top = 120
    Width = 75
    Height = 25
    Cancel = True
    Caption = #52712#49548
    ModalResult = 2
    TabOrder = 3
  end
end
