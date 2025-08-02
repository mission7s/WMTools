// CodeGear C++Builder
// Copyright (c) 1995, 2016 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMMediaTypeEditor.pas' rev: 31.00 (Windows)

#ifndef WmmediatypeeditorHPP
#define WmmediatypeeditorHPP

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
#include <WMUtils.hpp>
#include <Vcl.StdCtrls.hpp>
#include <Winapi.DirectShow9.hpp>
#include <Vcl.Mask.hpp>

//-- user supplied -----------------------------------------------------------

namespace Wmmediatypeeditor
{
//-- forward type declarations -----------------------------------------------
class DELPHICLASS TFormMediaType;
struct TGUIDDescription;
//-- type declarations -------------------------------------------------------
class PASCALIMPLEMENTATION TFormMediaType : public Vcl::Forms::TForm
{
	typedef Vcl::Forms::TForm inherited;
	
__published:
	Vcl::Stdctrls::TButton* btOK;
	Vcl::Stdctrls::TButton* btCancel;
	Vcl::Stdctrls::TComboBox* cbMajorTypes;
	Vcl::Stdctrls::TComboBox* cbSubTypes;
	Vcl::Stdctrls::TLabel* Label1;
	Vcl::Stdctrls::TLabel* Label2;
	Vcl::Stdctrls::TCheckBox* chkFixedSize;
	Vcl::Stdctrls::TCheckBox* chkTempCompress;
	Vcl::Stdctrls::TEdit* edSampleSize;
	Vcl::Stdctrls::TLabel* Label3;
	Vcl::Stdctrls::TComboBox* cbFormatType;
	Vcl::Stdctrls::TLabel* Label4;
	Vcl::Stdctrls::TMemo* Memo1;
	Vcl::Stdctrls::TLabel* lblFormatSize;
	Vcl::Stdctrls::TEdit* edFormatSize;
	void __fastcall FormShow(System::TObject* Sender);
	void __fastcall cbMajorTypesChange(System::TObject* Sender);
	void __fastcall cbSubTypesChange(System::TObject* Sender);
	void __fastcall chkFixedSizeClick(System::TObject* Sender);
	void __fastcall chkTempCompressClick(System::TObject* Sender);
	void __fastcall btOKClick(System::TObject* Sender);
	void __fastcall cbFormatTypeChange(System::TObject* Sender);
	void __fastcall edSampleSizeChange(System::TObject* Sender);
	
public:
	Wmutils::TMediaType* MediaType;
	void __fastcall RefreshMediaType(void);
	__fastcall virtual TFormMediaType(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TFormMediaType(void);
public:
	/* TCustomForm.CreateNew */ inline __fastcall virtual TFormMediaType(System::Classes::TComponent* AOwner, int Dummy) : Vcl::Forms::TForm(AOwner, Dummy) { }
	
public:
	/* TWinControl.CreateParented */ inline __fastcall TFormMediaType(HWND ParentWindow) : Vcl::Forms::TForm(ParentWindow) { }
	
};


struct DECLSPEC_DRECORD TGUIDDescription
{
public:
	System::UnicodeString name;
	GUID GUID;
};


typedef System::StaticArray<TGUIDDescription, 16> Wmmediatypeeditor__2;

typedef System::StaticArray<TGUIDDescription, 98> Wmmediatypeeditor__3;

typedef System::StaticArray<TGUIDDescription, 5> Wmmediatypeeditor__4;

//-- var, const, procedure ---------------------------------------------------
extern DELPHI_PACKAGE TFormMediaType* FormMediaType;
extern DELPHI_PACKAGE Wmmediatypeeditor__2 MajorTypes;
extern DELPHI_PACKAGE Wmmediatypeeditor__3 SubTypes;
extern DELPHI_PACKAGE Wmmediatypeeditor__4 FormatTypes;
}	/* namespace Wmmediatypeeditor */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMMEDIATYPEEDITOR)
using namespace Wmmediatypeeditor;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmmediatypeeditorHPP
