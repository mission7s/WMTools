//------------------------------------------------------------------------------
// File: mpegguids.h
//
// Desc: Universal ID's for the mpeg decoder property pages
//
// Copyright (c) 1996 - 2001, Microsoft Corporation.  All rights reserved.
//------------------------------------------------------------------------------


#ifdef __cplusplus
extern "C" {
#endif // __cplusplus

DEFINE_GUID(IID_IMpegVideoDecoder, 
0xEB1BB270, 0xF71F, 0x11CE, 0x8E, 0x85, 0x02, 0xc60, 0x8C, 0x9B, 0xAB, 0xA2);

DEFINE_GUID(CLSID_MpegAudioDecodePropertyPage, 
0xCC785860, 0xB2CA, 0x11CE, 0x8D, 0x2B, 0x00, 0xc00, 0xE2, 0x02, 0x59, 0x9C);

DEFINE_GUID(CLSID_MpegVideoDecodePropertyPage, 
0xE5B4EAA0, 0xB2CA, 0x11CE, 0x8D, 0x2B, 0x00, 0xc00, 0xE2, 0x02, 0x59, 0x9C);

DEFINE_GUID(CLSID_MMMpeg1VideoCodec, 
0xeafd3a00, 0xa2c7, 0x11d0, 0xb0, 0xac, 0x00, 0xc60, 0x97, 0x70, 0x7a, 0x2c);

DEFINE_GUID(VIDEO_DECODER_CLSID, 
0xeafd3a00, 0xa2c7, 0x11d0, 0xb0, 0xac, 0x00, 0xc60, 0x97, 0x70, 0x7a, 0x2c);

DEFINE_GUID(CLSID_MMMpeg1AudioCodec, 
0x2cd28f20, 0xa2c8, 0x11d0, 0xb0, 0xac, 0x00, 0xc60, 0x97, 0x70, 0x7a, 0x2c);

DEFINE_GUID(AUDIO_DECODER_CLSID, 
0x2cd28f20, 0xa2c8, 0x11d0, 0xb0, 0xac, 0x00, 0xc60, 0x97, 0x70, 0x7a, 0x2c);

// Structure to describe the caps of the mpeg video decoder.
typedef struct tagMPEGVideoDecoderCaps
{
    DWORD             dwVideoMaxBitRate;    
} MPEGVideoDecoderCaps;


// --------------------------------------------------------------------------------------
// Structure to hold the contents of an Mpeg 1 sequence header.                        //
// This structure come from mpgvideo.h in DXMedia SDK!!                                //
// --------------------------------------------------------------------------------------
typedef struct tagSeqHdrInfo
{
    long              lWidth;    
    long              lHeight;
	long              lvbv;
	REFERENCE_TIME    lPictureTime;
	long              lTimePerFrame;
    long              lBitRate;
    long              lXPelsPerMeter;
	long              lYPelsPerMeter;
	DWORD             dwStartTimeCode;
	long              lActualHeaderLen;
    byte              bRawHeader[140];
} SeqHdrInfo;


// --------------------------------------------------------------------------------------


DECLARE_INTERFACE_(IMpegVideoDecoder, IUnknown) {

    STDMETHOD(get_CurrentDecoderOption) (THIS_
                           _Out_ DWORD *pOptions   /* [out] */
                           ) PURE;

    STDMETHOD(set_CurrentDecoderOption) (THIS_
                           DWORD Options     /* [in] */
                           ) PURE;

    STDMETHOD(get_DefaultDecoderOption) (THIS_
                           _Out_ DWORD *pOptions   /* [out] */
                           ) PURE;

    STDMETHOD(set_DefaultDecoderOption) (THIS_
                           DWORD Options     /* [in] */
                           ) PURE;

    STDMETHOD(get_QualityMsgProcessing) (THIS_
                           _Out_ BOOL *pfIgnore   /* [out] */
                           ) PURE;

    STDMETHOD(set_QualityMsgProcessing) (THIS_
                           BOOL fIgnore     /* [in] */
                           ) PURE;

    STDMETHOD(get_GreyScaleOutput) (THIS_
                           _Out_ BOOL *pfGrey   /* [out] */
                           ) PURE;

    STDMETHOD(set_GreyScaleOutput) (THIS_
                           BOOL fGrey     /* [in] */
                           ) PURE;

    STDMETHOD(get_SequenceHeader) (THIS_
                           _Out_ SeqHdrInfo *pSeqHdrInfo   /* [out] */
                           ) PURE;

    STDMETHOD(get_OutputFormat) (THIS_
                           _Out_ DWORD *pOutputFormat   /* [out] */
                           ) PURE;

    STDMETHOD(get_FrameStatistics) (THIS_
						   _Out_ DWORD *pIFramesDecoded,
								 DWORD *pPFramesDecoded,
								 DWORD *pBFramesDecoded,
								 DWORD *pIFramesSkipped,
								 DWORD *pPFramesSkipped,
								 DWORD *pBFramesSkipped   /* [out] */
                           ) PURE;

	STDMETHOD(ResetFrameStatistics()) PURE;

    STDMETHOD(get_DecoderPaletteInfo) (THIS_
						   _Out_ PDWORD *lpdwFirstEntry,
								 PDWORD *lpdwLastEntry   /* [out] */
                           ) PURE;

    STDMETHOD(get_DecoderPaletteEntries) (THIS_
						   _Out_ DWORD *dwStartEntry,
						         DWORD *dwNumEntries   /* [out] */
                           ) PURE;

    STDMETHOD(get_EncryptionKey) (THIS_
                           _Out_ DWORD *dwEncrptionKey   /* [out] */
                           ) PURE;

    STDMETHOD(put_EncryptionKey) (THIS_
                           DWORD dwEncrptionKey     /* [in] */
                           ) PURE;

    STDMETHOD(get_DecoderCaps) (THIS_
                           _Out_ MPEGVideoDecoderCaps *pCaps   /* [out] */
                           ) PURE;

 };

#ifdef __cplusplus
}
#endif // __cplusplus
