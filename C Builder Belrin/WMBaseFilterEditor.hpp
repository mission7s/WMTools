// CodeGear C++Builder
// Copyright (c) 1995, 2016 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMBaseFilterEditor.pas' rev: 31.00 (Windows)

#ifndef WmbasefiltereditorHPP
#define WmbasefiltereditorHPP

#pragma delphiheader begin
#pragma option push
#pragma option -w-      // All warnings off
#pragma option -Vx      // Zero-length empty class member 
#pragma pack(push,8)
#include <System.hpp>
#include <SysInit.hpp>
#include <Winapi.Windows.hpp>
#include <Winapi.Messages.hpp>
#include <System.SysUtils.hpp>
#include <System.Classes.hpp>
#include <Vcl.Graphics.hpp>
#include <Vcl.Controls.hpp>
#include <Vcl.Forms.hpp>
#include <Vcl.Dialogs.hpp>
#include <Vcl.StdCtrls.hpp>
#include <Winapi.DirectShow9.hpp>
#include <Vcl.ComCtrls.hpp>
#include <Vcl.Menus.hpp>
#include <Vcl.ExtCtrls.hpp>
#include <Vcl.Buttons.hpp>
#include <WMTools.hpp>
#include <WMUtils.hpp>
#include <System.Types.hpp>
#include <System.UITypes.hpp>

//-- user supplied -----------------------------------------------------------

namespace Wmbasefiltereditor
{
//-- forward type declarations -----------------------------------------------
class DELPHICLASS TFormBaseFilter;
struct TDSitf;
struct TNodeItem;
//-- type declarations -------------------------------------------------------
class PASCALIMPLEMENTATION TFormBaseFilter : public Vcl::Forms::TForm
{
	typedef Vcl::Forms::TForm inherited;
	
__published:
	Vcl::Stdctrls::TButton* btOK;
	Vcl::Stdctrls::TButton* btCancel;
	Vcl::Menus::TPopupMenu* PopupMenu;
	Vcl::Menus::TMenuItem* PropertyPage;
	Vcl::Menus::TMenuItem* VFWDisplay;
	Vcl::Menus::TMenuItem* VFWFormat;
	Vcl::Menus::TMenuItem* VFWSource;
	Vcl::Menus::TMenuItem* VFWConfig;
	Vcl::Menus::TMenuItem* VFWCapture;
	Vcl::Menus::TMenuItem* Config1;
	Vcl::Menus::TMenuItem* VFWAbout;
	Vcl::Menus::TPopupMenu* PinMenu;
	Vcl::Menus::TMenuItem* PinProperty;
	Vcl::Comctrls::TPageControl* PageControl1;
	Vcl::Comctrls::TTabSheet* SelectorSheet;
	Vcl::Stdctrls::TLabel* Label1;
	Vcl::Stdctrls::TLabel* Label2;
	Vcl::Stdctrls::TLabel* Label6;
	Vcl::Comctrls::TTreeView* Filters;
	Vcl::Stdctrls::TListBox* Interfaces;
	Vcl::Stdctrls::TListBox* Pins;
	Vcl::Comctrls::TTabSheet* PinsSheet;
	Vcl::Stdctrls::TLabel* Label3;
	Vcl::Stdctrls::TLabel* Label4;
	Vcl::Stdctrls::TLabel* Label5;
	Vcl::Stdctrls::TListBox* Pins1;
	Vcl::Stdctrls::TListBox* PinInterfaces;
	Vcl::Stdctrls::TListBox* MediaTypes;
	Vcl::Stdctrls::TMemo* MonikerTag;
	Vcl::Buttons::TSpeedButton* InfoBtn;
	Vcl::Comctrls::TTabSheet* InfoSheet;
	Vcl::Extctrls::TPanel* Panel1;
	Vcl::Extctrls::TPanel* Panel2;
	Vcl::Stdctrls::TLabel* Label7;
	Vcl::Stdctrls::TLabel* Label8;
	Vcl::Stdctrls::TLabel* Label9;
	Vcl::Stdctrls::TLabel* Label10;
	Vcl::Stdctrls::TLabel* Label11;
	Vcl::Stdctrls::TLabel* Label12;
	Vcl::Stdctrls::TLabel* Label13;
	Vcl::Stdctrls::TLabel* Label14;
	Vcl::Stdctrls::TLabel* Label15;
	Vcl::Extctrls::TImage* Image1;
	Vcl::Extctrls::TImage* Image2;
	Vcl::Extctrls::TImage* Image3;
	Vcl::Extctrls::TImage* Image4;
	Vcl::Extctrls::TImage* Image5;
	Vcl::Extctrls::TImage* Image6;
	Vcl::Extctrls::TImage* Image7;
	Vcl::Stdctrls::TLabel* Label16;
	Vcl::Stdctrls::TLabel* Label17;
	Wmtools::TWMFilterGraph* WMFilterGraph;
	Wmtools::TWMFilter* WMFilter;
	void __fastcall FormShow(System::TObject* Sender);
	void __fastcall FormCloseQuery(System::TObject* Sender, bool &CanClose);
	void __fastcall PopupMenuPopup(System::TObject* Sender);
	void __fastcall PropertyPageClick(System::TObject* Sender);
	void __fastcall VFWDisplayClick(System::TObject* Sender);
	void __fastcall VFWFormatClick(System::TObject* Sender);
	void __fastcall VFWSourceClick(System::TObject* Sender);
	void __fastcall Config1Click(System::TObject* Sender);
	void __fastcall VFWAboutClick(System::TObject* Sender);
	void __fastcall PinMenuPopup(System::TObject* Sender);
	void __fastcall PinPropertyClick(System::TObject* Sender);
	void __fastcall PinsSheetShow(System::TObject* Sender);
	void __fastcall Pins1Click(System::TObject* Sender);
	void __fastcall InterfacesDblClick(System::TObject* Sender);
	void __fastcall PinInterfacesDblClick(System::TObject* Sender);
	void __fastcall PinsDrawItem(Vcl::Controls::TWinControl* Control, int Index, const System::Types::TRect &Rect, Winapi::Windows::TOwnerDrawState State);
	void __fastcall FiltersChange(System::TObject* Sender, Vcl::Comctrls::TTreeNode* Node);
	void __fastcall PinsMeasureItem(Vcl::Controls::TWinControl* Control, int Index, int &Height);
	void __fastcall FiltersDblClick(System::TObject* Sender);
	void __fastcall FiltersCustomDrawItem(Vcl::Comctrls::TCustomTreeView* Sender, Vcl::Comctrls::TTreeNode* Node, Vcl::Comctrls::TCustomDrawState State, bool &DefaultDraw);
	void __fastcall InfoBtnClick(System::TObject* Sender);
	
public:
	Wmutils::TSysDevEnum* SysDevEnum;
	Wmutils::TPinList* PinList;
	Vcl::Graphics::TBitmap* InPinPic;
	Vcl::Graphics::TBitmap* OutPinPic;
	__fastcall virtual TFormBaseFilter(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TFormBaseFilter(void);
	void __fastcall RefreshTree(void);
	void __fastcall GetFilterInfo(void);
public:
	/* TCustomForm.CreateNew */ inline __fastcall virtual TFormBaseFilter(System::Classes::TComponent* AOwner, int Dummy) : Vcl::Forms::TForm(AOwner, Dummy) { }
	
public:
	/* TWinControl.CreateParented */ inline __fastcall TFormBaseFilter(HWND ParentWindow) : Vcl::Forms::TForm(ParentWindow) { }
	
};


struct DECLSPEC_DRECORD TDSitf
{
public:
	System::UnicodeString name;
	GUID itf;
};


typedef TNodeItem *pNodeItem;

struct DECLSPEC_DRECORD TNodeItem
{
public:
	int Index;
	System::Uitypes::TColor Color;
	System::WideString MonikerStr;
};


typedef System::StaticArray<TDSitf, 383> Wmbasefiltereditor__2;

//-- var, const, procedure ---------------------------------------------------
extern DELPHI_PACKAGE System::StaticArray<System::Uitypes::TColor, 5> FilterColors;
extern DELPHI_PACKAGE Wmbasefiltereditor__2 DSItfs;
extern DELPHI_PACKAGE TFormBaseFilter* FormBaseFilter;
}	/* namespace Wmbasefiltereditor */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMBASEFILTEREDITOR)
using namespace Wmbasefiltereditor;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmbasefiltereditorHPP
