// CodeGear C++Builder
// Copyright (c) 1995, 2017 by Embarcadero Technologies, Inc.
// All rights reserved

// (DO NOT EDIT: machine generated header) 'WMOleDrag.pas' rev: 32.00 (Windows)

#ifndef WmoledragHPP
#define WmoledragHPP

#pragma delphiheader begin
#pragma option push
#pragma option -w-      // All warnings off
#pragma option -Vx      // Zero-length empty class member 
#pragma pack(push,8)
#include <System.hpp>
#include <SysInit.hpp>
#include <Winapi.Windows.hpp>
#include <System.SysUtils.hpp>
#include <Winapi.ActiveX.hpp>
#include <Winapi.ShellAPI.hpp>
#include <Winapi.ShlObj.hpp>
#include <System.Classes.hpp>
#include <Vcl.Clipbrd.hpp>

//-- user supplied -----------------------------------------------------------

namespace Wmoledrag
{
//-- forward type declarations -----------------------------------------------
class DELPHICLASS TWMOleDrag;
class DELPHICLASS TDropTarget;
class DELPHICLASS TEnumFormatEtc;
class DELPHICLASS TDropSource;
//-- type declarations -------------------------------------------------------
enum DECLSPEC_DENUM TDragType : unsigned char { dtCopy, dtMove, dtLink };

typedef System::Set<TDragType, TDragType::dtCopy, TDragType::dtLink> TDragTypes;

enum DECLSPEC_DENUM TDragResult : unsigned char { drDropCopy, drDropMove, drDropLink, drCancel, drOutMemory, drUnknown };

typedef void __fastcall (__closure *TDragFileEvent)(System::TObject* Sender, System::Classes::TStrings* Files);

typedef void __fastcall (__closure *TSourceDropEvent)(System::TObject* Sender, TDragType DragType, bool &ContinueDrop);

typedef void __fastcall (__closure *TSourceFeedbackEvent)(System::TObject* Sender, int Effect, bool &UseDefaultCursors);

class PASCALIMPLEMENTATION TWMOleDrag : public System::Classes::TComponent
{
	typedef System::Classes::TComponent inherited;
	
private:
	bool FEnabled;
	bool FAllExt;
	TDragTypes FDragTypes;
	System::Classes::TStrings* FFilter;
	System::Classes::TList* FHandleList;
	TDragFileEvent FDragEnterFile;
	TDragFileEvent FDragOverFile;
	System::Classes::TNotifyEvent FDragLeaveFile;
	TDragFileEvent FDragDropFile;
	System::Classes::TStrings* FSourceFiles;
	TSourceFeedbackEvent FSourceFeedBackEvent;
	TSourceDropEvent FSourceDropEvent;
	void __fastcall SetFilter(System::Classes::TStrings* Strings);
	void __fastcall SetSourceFiles(System::Classes::TStrings* Value);
	
public:
	__fastcall virtual TWMOleDrag(System::Classes::TComponent* AOwner);
	__fastcall virtual ~TWMOleDrag(void);
	bool __fastcall CopyToClipboard(void);
	bool __fastcall CutToClipboard(void);
	TDragResult __fastcall DragExecute(void);
	void __fastcall RegisterHandle(NativeUInt Handle);
	
__published:
	__property bool AllExt = {read=FAllExt, write=FAllExt, nodefault};
	__property bool Enabled = {read=FEnabled, write=FEnabled, default=1};
	__property System::Classes::TStrings* Filter = {read=FFilter, write=SetFilter};
	__property TDragTypes SourceDragTypes = {read=FDragTypes, write=FDragTypes, nodefault};
	__property System::Classes::TStrings* SourceFiles = {read=FSourceFiles, write=SetSourceFiles};
	__property TDragFileEvent OnDragEnterFile = {read=FDragEnterFile, write=FDragEnterFile};
	__property TDragFileEvent OnDragOverFile = {read=FDragOverFile, write=FDragOverFile};
	__property System::Classes::TNotifyEvent OnDragLeaveFile = {read=FDragLeaveFile, write=FDragLeaveFile};
	__property TDragFileEvent OnDragDropFile = {read=FDragDropFile, write=FDragDropFile};
	__property TSourceFeedbackEvent OnSourceFeedback = {read=FSourceFeedBackEvent, write=FSourceFeedBackEvent};
	__property TSourceDropEvent OnSourceDrop = {read=FSourceDropEvent, write=FSourceDropEvent};
};


#pragma pack(push,4)
class PASCALIMPLEMENTATION TDropTarget : public System::TInterfacedObject
{
	typedef System::TInterfacedObject inherited;
	
private:
	TWMOleDrag* FOwner;
	bool FOK;
	System::Classes::TStringList* FDragFiles;
	bool __fastcall CheckFilter(const System::UnicodeString FileName);
	
protected:
	HRESULT __stdcall DragEnter(const _di_IDataObject DataObj, int grfKeyState, const System::Types::TPoint pt, int &dwEffect);
	HRESULT __stdcall DragOver(int grfKeyState, const System::Types::TPoint pt, int &dwEffect);
	HRESULT __stdcall DragLeave(void);
	HRESULT __stdcall Drop(const _di_IDataObject DataObj, int grfKeyState, const System::Types::TPoint pt, int &dwEffect);
	void __fastcall Checking(const _di_IDataObject DataObj);
	
public:
	__fastcall TDropTarget(TWMOleDrag* AOwner);
	__fastcall virtual ~TDropTarget(void);
private:
	void *__IDropTarget;	// IDropTarget 
	
public:
	#if defined(MANAGED_INTERFACE_OPERATORS)
	// {00000122-0000-0000-C000-000000000046}
	operator _di_IDropTarget()
	{
		_di_IDropTarget intf;
		this->GetInterface(intf);
		return intf;
	}
	#else
	operator IDropTarget*(void) { return (IDropTarget*)&__IDropTarget; }
	#endif
	
};

#pragma pack(pop)

typedef System::StaticArray<tagFORMATETC, 256> TFormatList;

typedef TFormatList *PFormatList;

#pragma pack(push,4)
class PASCALIMPLEMENTATION TEnumFormatEtc : public System::TInterfacedObject
{
	typedef System::TInterfacedObject inherited;
	
private:
	TFormatList *FFormatList;
	int FFormatCount;
	int FIndex;
	
public:
	__fastcall TEnumFormatEtc(PFormatList FormatList, int FormatCount, int Index);
	HRESULT __stdcall Next(int Celt, /* out */ void *Elt, System::PLongInt PCeltFetched);
	HRESULT __stdcall Skip(int Celt);
	HRESULT __stdcall Reset(void);
	HRESULT __stdcall Clone(/* out */ _di_IEnumFORMATETC &Enum);
public:
	/* TObject.Destroy */ inline __fastcall virtual ~TEnumFormatEtc(void) { }
	
private:
	void *__IEnumFORMATETC;	// IEnumFORMATETC 
	
public:
	#if defined(MANAGED_INTERFACE_OPERATORS)
	// {00000103-0000-0000-C000-000000000046}
	operator _di_IEnumFORMATETC()
	{
		_di_IEnumFORMATETC intf;
		this->GetInterface(intf);
		return intf;
	}
	#else
	operator IEnumFORMATETC*(void) { return (IEnumFORMATETC*)&__IEnumFORMATETC; }
	#endif
	
};

#pragma pack(pop)

#pragma pack(push,4)
class PASCALIMPLEMENTATION TDropSource : public System::TInterfacedObject
{
	typedef System::TInterfacedObject inherited;
	
private:
	TWMOleDrag* FOwner;
	System::StaticArray<tagFORMATETC, 20> FDataFormats;
	int FDataFormatsCount;
	int FFeedbackEffect;
	
protected:
	HRESULT __stdcall QueryContinueDrag(System::LongBool EscapePressed, int grfKeyState);
	HRESULT __stdcall GiveFeedback(int dwEffect);
	HRESULT __stdcall GetData(const tagFORMATETC &FormatEtcIn, /* out */ tagSTGMEDIUM &Medium);
	HRESULT __stdcall GetDataHere(const tagFORMATETC &FormatEtc, /* out */ tagSTGMEDIUM &Medium);
	HRESULT __stdcall QueryGetData(const tagFORMATETC &FormatEtc);
	HRESULT __stdcall GetCanonicalFormatEtc(const tagFORMATETC &FormatEtc, /* out */ tagFORMATETC &FormatEtcout);
	HRESULT __stdcall SetData(const tagFORMATETC &FormatEtc, tagSTGMEDIUM &Medium, System::LongBool Release);
	HRESULT __stdcall EnumFormatEtc(int dwDirection, /* out */ _di_IEnumFORMATETC &EnumFormatEtc);
	HRESULT __stdcall dAdvise(const tagFORMATETC &FormatEtc, int advf, const _di_IAdviseSink advsink, /* out */ int &dwConnection);
	HRESULT __stdcall dUnadvise(int dwConnection);
	HRESULT __stdcall EnumdAdvise(/* out */ _di_IEnumSTATDATA &EnumAdvise);
	virtual void __fastcall AddFormatEtc(System::Word cfFmt, Winapi::Activex::PDVTargetDevice pt, int dwAsp, int lInd, int tym);
	bool __fastcall ToClipboard(int Effect);
	virtual bool __fastcall IsToClipboard(void);
	
public:
	__fastcall TDropSource(TWMOleDrag* AOwner);
	TDragResult __fastcall DragExecute(void);
public:
	/* TObject.Destroy */ inline __fastcall virtual ~TDropSource(void) { }
	
private:
	void *__IDataObject;	// IDataObject 
	void *__IDropSource;	// IDropSource 
	
public:
	#if defined(MANAGED_INTERFACE_OPERATORS)
	// {0000010E-0000-0000-C000-000000000046}
	operator _di_IDataObject()
	{
		_di_IDataObject intf;
		this->GetInterface(intf);
		return intf;
	}
	#else
	operator IDataObject*(void) { return (IDataObject*)&__IDataObject; }
	#endif
	#if defined(MANAGED_INTERFACE_OPERATORS)
	// {00000121-0000-0000-C000-000000000046}
	operator _di_IDropSource()
	{
		_di_IDropSource intf;
		this->GetInterface(intf);
		return intf;
	}
	#else
	operator IDropSource*(void) { return (IDropSource*)&__IDropSource; }
	#endif
	
};

#pragma pack(pop)

//-- var, const, procedure ---------------------------------------------------
}	/* namespace Wmoledrag */
#if !defined(DELPHIHEADER_NO_IMPLICIT_NAMESPACE_USE) && !defined(NO_USING_NAMESPACE_WMOLEDRAG)
using namespace Wmoledrag;
#endif
#pragma pack(pop)
#pragma option pop

#pragma delphiheader end.
//-- end unit ----------------------------------------------------------------
#endif	// WmoledragHPP
