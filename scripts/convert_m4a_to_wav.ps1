param(
    [string]$InputPath = "C:\Users\chihaya\.gemini\antigravity\brain\7cae0493-dcbd-4cf8-996c-9efa88374ded\.user_uploaded\uploaded_media_1798622967403.m4a",
    [string]$OutputPath = "C:\Users\chihaya\.gemini\antigravity\scratch\gm_miyazaki_way_home\build_out\sound\miyazaki_home\bgm_miyazaki_365.wav"
)

$ErrorActionPreference = "Stop"

$code = @"
using System;
using System.IO;
using System.Runtime.InteropServices;

public static class MfAudioDecoder {
    static readonly Guid MFMediaType_Audio = new Guid("73647561-0000-0010-8000-00aa00389b71");
    static readonly Guid MFAudioFormat_PCM = new Guid("00000001-0000-0010-8000-00aa00389b71");
    static readonly Guid MF_MT_MAJOR_TYPE = new Guid("48eba18e-f8c9-4687-bf11-0a74c9f96a8f");
    static readonly Guid MF_MT_SUBTYPE = new Guid("f7e34c9a-42e8-4714-b74b-cb29d72c35e5");
    static readonly Guid MF_MT_AUDIO_NUM_CHANNELS = new Guid("37e48bf5-645e-4c5b-89de-ada9e29b696a");
    static readonly Guid MF_MT_AUDIO_SAMPLES_PER_SECOND = new Guid("5faeeae7-0290-4c31-9e8a-c534f68d9dba");
    static readonly Guid MF_MT_AUDIO_BITS_PER_SAMPLE = new Guid("f2deb57f-40fa-4764-aa33-ed4f2d1ff669");
    static readonly Guid MF_MT_AUDIO_BLOCK_ALIGNMENT = new Guid("322de230-9eeb-43bd-ab7a-ff412251541d");
    static readonly Guid MF_MT_AUDIO_AVG_BYTES_PER_SECOND = new Guid("1aab75c8-cfef-451c-ab95-ac034b8e1731");

    const uint MF_SOURCE_READER_FIRST_AUDIO_STREAM = 0xFFFFFFFD;
    const uint MF_SOURCE_READER_ALL_STREAMS = 0xFFFFFFFE;
    const uint MF_SOURCE_READERF_ENDOFSTREAM = 0x00000002;
    const uint MFSTARTUP_NOSOCKET = 0x1;
    const uint MF_VERSION = 0x00020070;

    [DllImport("mfplat.dll", ExactSpelling = true)]
    static extern int MFStartup(uint version, uint dwFlags);

    [DllImport("mfplat.dll", ExactSpelling = true)]
    static extern int MFShutdown();

    [DllImport("mfplat.dll", ExactSpelling = true)]
    static extern int MFCreateMediaType(out IMFMediaType ppMFType);

    [DllImport("mfreadwrite.dll", ExactSpelling = true, CharSet = CharSet.Unicode)]
    static extern int MFCreateSourceReaderFromURL(string pwszURL, IntPtr pAttributes, out IMFSourceReader ppSourceReader);

    [ComImport, Guid("2cd2d921-c447-44a7-a13c-4adabfc247e3"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IMFAttributes {
        void GetItem(); void GetItemType(); void CompareItem(); void Compare();
        void GetUINT32(ref Guid guidKey, out uint punValue);
        void GetUINT64(); void GetDouble(); void GetGUID();
        void GetStringLength(); void GetString(); void GetAllocatedString();
        void GetBlobSize(); void GetBlob(); void GetAllocatedBlob(); void GetUnknown();
        void SetItem(); void DeleteItem(); void DeleteAllItems();
        [PreserveSig] int SetUINT32(ref Guid guidKey, uint unValue);
        void SetUINT64(); void SetDouble();
        [PreserveSig] int SetGUID(ref Guid guidKey, ref Guid guidValue);
        void SetString(); void SetBlob(); void SetUnknown();
        void LockStore(); void UnlockStore(); void GetCount(); void GetItemByIndex(); void CopyAllItems();
    }

    [ComImport, Guid("44ae0fa8-ea31-4109-8d2e-4cae4997c555"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IMFMediaType {
        // IMFAttributes (30 methods)
        void GetItem(); void GetItemType(); void CompareItem(); void Compare();
        void GetUINT32(ref Guid guidKey, out uint punValue);
        void GetUINT64(); void GetDouble(); void GetGUID();
        void GetStringLength(); void GetString(); void GetAllocatedString();
        void GetBlobSize(); void GetBlob(); void GetAllocatedBlob(); void GetUnknown();
        void SetItem(); void DeleteItem(); void DeleteAllItems();
        [PreserveSig] int SetUINT32(ref Guid guidKey, uint unValue);
        void SetUINT64(); void SetDouble();
        [PreserveSig] int SetGUID(ref Guid guidKey, ref Guid guidValue);
        void SetString(); void SetBlob(); void SetUnknown();
        void LockStore(); void UnlockStore(); void GetCount(); void GetItemByIndex(); void CopyAllItems();
        // IMFMediaType (5 methods)
        void GetMajorType(); void IsCompressedFormat(); void IsEqual(); void GetRepresentation(); void FreeRepresentation();
    }

    [ComImport, Guid("c40a00f2-b93a-4d80-ae8c-5a1c634f58e4"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IMFSample {
        // IMFAttributes (30 methods)
        void GetItem(); void GetItemType(); void CompareItem(); void Compare();
        void GetUINT32(); void GetUINT64(); void GetDouble(); void GetGUID();
        void GetStringLength(); void GetString(); void GetAllocatedString();
        void GetBlobSize(); void GetBlob(); void GetAllocatedBlob(); void GetUnknown();
        void SetItem(); void DeleteItem(); void DeleteAllItems();
        void SetUINT32(); void SetUINT64(); void SetDouble(); void SetGUID();
        void SetString(); void SetBlob(); void SetUnknown();
        void LockStore(); void UnlockStore(); void GetCount(); void GetItemByIndex(); void CopyAllItems();
        // IMFSample methods
        void GetSampleFlags(); void SetSampleFlags(); void GetSampleTime(); void SetSampleTime();
        void GetSampleDuration(); void SetSampleDuration(); void GetBufferCount(); void GetBufferByIndex();
        [PreserveSig] int ConvertToContiguousBuffer(out IMFMediaBuffer ppBuffer);
        void AddBuffer(); void RemoveBufferByIndex(); void RemoveAllBuffers(); void GetTotalLength(); void CopyToBuffer();
    }

    [ComImport, Guid("045fa593-8799-42b8-bc8d-8968c6453507"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IMFMediaBuffer {
        [PreserveSig] int Lock(out IntPtr ppbBuffer, out uint pcbMaxLength, out uint pcbCurrentLength);
        [PreserveSig] int Unlock();
        [PreserveSig] int GetCurrentLength(out uint pcbCurrentLength);
        [PreserveSig] int SetCurrentLength(uint cbCurrentLength);
    }

    [ComImport, Guid("70ae66f2-c809-4e4f-8915-bdcb406b7993"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IMFSourceReader {
        [PreserveSig] int GetStreamSelection(uint dwStreamIndex, out bool pfSelected);
        [PreserveSig] int SetStreamSelection(uint dwStreamIndex, bool fSelected);
        [PreserveSig] int GetNativeMediaType(uint dwStreamIndex, uint dwMediaTypeIndex, out IMFMediaType ppMediaType);
        [PreserveSig] int GetCurrentMediaType(uint dwStreamIndex, out IMFMediaType ppMediaType);
        [PreserveSig] int SetCurrentMediaType(uint dwStreamIndex, IntPtr pdwReserved, IMFMediaType pMediaType);
        [PreserveSig] int SetCurrentPosition(ref Guid guidTimeFormat, IntPtr varPosition);
        [PreserveSig] int ReadSample(uint dwStreamIndex, uint dwControlFlags, out uint pdwActualStreamIndex, out uint pdwStreamFlags, out long pllTimestamp, out IMFSample ppSample);
        [PreserveSig] int Flush(uint dwStreamIndex);
        [PreserveSig] int GetServiceForStream();
        [PreserveSig] int GetPresentationAttribute();
    }

    static void Check(int hr, string label) {
        if (hr < 0) throw new COMException(label + " failed: 0x" + hr.ToString("X8"), hr);
    }

    public static void DecodeToWav(string inPath, string outPath, uint sampleRate, uint channels, uint bitsPerSample) {
        Check(MFStartup(MF_VERSION, MFSTARTUP_NOSOCKET), "MFStartup");
        try {
            IMFSourceReader reader;
            Check(MFCreateSourceReaderFromURL(inPath, IntPtr.Zero, out reader), "MFCreateSourceReaderFromURL");
            Check(reader.SetStreamSelection(MF_SOURCE_READER_ALL_STREAMS, false), "DeselectAll");
            Check(reader.SetStreamSelection(MF_SOURCE_READER_FIRST_AUDIO_STREAM, true), "SelectAudio");

            IMFMediaType outType;
            Check(MFCreateMediaType(out outType), "MFCreateMediaType");
            Guid gAudio = MFMediaType_Audio, gPcm = MFAudioFormat_PCM;
            Guid kMajor = MF_MT_MAJOR_TYPE, kSub = MF_MT_SUBTYPE;
            Guid kCh = MF_MT_AUDIO_NUM_CHANNELS, kSr = MF_MT_AUDIO_SAMPLES_PER_SECOND, kBits = MF_MT_AUDIO_BITS_PER_SAMPLE;
            Guid kAlign = MF_MT_AUDIO_BLOCK_ALIGNMENT, kAvg = MF_MT_AUDIO_AVG_BYTES_PER_SECOND;
            uint blockAlign = channels * (bitsPerSample / 8);
            uint avgBytes = sampleRate * blockAlign;

            Check(outType.SetGUID(ref kMajor, ref gAudio), "SetMajor");
            Check(outType.SetGUID(ref kSub, ref gPcm), "SetSub");
            Check(outType.SetUINT32(ref kCh, channels), "SetChannels");
            Check(outType.SetUINT32(ref kSr, sampleRate), "SetSampleRate");
            Check(outType.SetUINT32(ref kBits, bitsPerSample), "SetBits");
            Check(outType.SetUINT32(ref kAlign, blockAlign), "SetBlockAlign");
            Check(outType.SetUINT32(ref kAvg, avgBytes), "SetAvgBytes");
            Check(reader.SetCurrentMediaType(MF_SOURCE_READER_FIRST_AUDIO_STREAM, IntPtr.Zero, outType), "SetCurrentMediaType");
            Marshal.ReleaseComObject(outType);

            Directory.CreateDirectory(Path.GetDirectoryName(outPath));
            using (var fs = new FileStream(outPath, FileMode.Create, FileAccess.Write, FileShare.None))
            using (var bw = new BinaryWriter(fs)) {
                // Placeholder 44-byte RIFF/WAVE header
                bw.Write(new byte[44]);
                long totalDataBytes = 0;
                byte[] copyBuf = new byte[65536];

                while (true) {
                    uint streamIdx, flags;
                    long ts;
                    IMFSample sample;
                    Check(reader.ReadSample(MF_SOURCE_READER_FIRST_AUDIO_STREAM, 0, out streamIdx, out flags, out ts, out sample), "ReadSample");
                    if ((flags & MF_SOURCE_READERF_ENDOFSTREAM) != 0) {
                        if (sample != null) Marshal.ReleaseComObject(sample);
                        break;
                    }
                    if (sample == null) continue;
                    IMFMediaBuffer buf;
                    Check(sample.ConvertToContiguousBuffer(out buf), "ConvertToContiguousBuffer");
                    IntPtr ptr;
                    uint maxLen, curLen;
                    Check(buf.Lock(out ptr, out maxLen, out curLen), "Lock");
                    if (curLen > 0) {
                        if (copyBuf.Length < curLen) copyBuf = new byte[curLen];
                        Marshal.Copy(ptr, copyBuf, 0, (int)curLen);
                        fs.Write(copyBuf, 0, (int)curLen);
                        totalDataBytes += curLen;
                    }
                    buf.Unlock();
                    Marshal.ReleaseComObject(buf);
                    Marshal.ReleaseComObject(sample);
                }

                // Patch RIFF/WAVE header
                fs.Seek(0, SeekOrigin.Begin);
                bw.Write(System.Text.Encoding.ASCII.GetBytes("RIFF"));
                bw.Write((uint)(36 + totalDataBytes));
                bw.Write(System.Text.Encoding.ASCII.GetBytes("WAVE"));
                bw.Write(System.Text.Encoding.ASCII.GetBytes("fmt "));
                bw.Write((uint)16);
                bw.Write((ushort)1); // PCM
                bw.Write((ushort)channels);
                bw.Write((uint)sampleRate);
                bw.Write((uint)avgBytes);
                bw.Write((ushort)blockAlign);
                bw.Write((ushort)bitsPerSample);
                bw.Write(System.Text.Encoding.ASCII.GetBytes("data"));
                bw.Write((uint)totalDataBytes);
                Console.WriteLine("DECODED_BYTES=" + totalDataBytes);
            }
            Marshal.ReleaseComObject(reader);
        } finally {
            MFShutdown();
        }
    }
}
"@

Add-Type -TypeDefinition $code -Language CSharp
[MfAudioDecoder]::DecodeToWav($InputPath, $OutputPath, 44100, 2, 16)
Write-Output ("OK WAV: " + $OutputPath + " (" + (Get-Item $OutputPath).Length + " bytes)")
