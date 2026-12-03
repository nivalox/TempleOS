// CI Build
// Run inside TempleOS by the GitHub workflow in .github/workflows/build-iso.yml.
// Copies the repo from the CI drive, builds the ISO, copies it back and reboots.
//
// The workflow sets CI_DRV to the drive letter TempleOS gives the CI disk, and
// types the command that runs this file after boot. No setup on the base image.

#define CI_DRV "D"
#define CI_LOG CI_DRV ":/CI.LOG"

U0 CILog(U8 *msg)
{
  "%s\n",msg;
  FileWrite(CI_LOG,msg,StrLen(msg)); // Replaced each time, so it keeps the last stage
}

U0 CIBuild()
{
  U8 *dirs[8]={"Adam","Apps","Compiler","Demo","Doc","Downloads","Kernel","Misc"};
  U8 *src,*dst;
  I64 i;
  try {
    CILog("Copy repo");
    Copy(CI_DRV ":/repo/*","C:/");
    for (i=0;i<8;i++) {
      src=MStrPrint("%s:/repo/%s",CI_DRV,dirs[i]);
      dst=MStrPrint("C:/%s",dirs[i]);
      CopyTree(src,dst);
      Free(src);
      Free(dst);
    }
    CILog("Build ISO");
    ExeFile("C:/Misc/DoDistro"); // Writes /Tmp/MyDistro.ISO.C
    CILog("Copy ISO out");
    Copy("C:/Tmp/MyDistro.ISO.C",CI_DRV ":/OUT.ISO");
    CILog("Done");
  } catch {
    CILog("Failed");
    PutExcept;
  }
  Reboot; // QEMU runs with -no-reboot, so this ends the job
}

CIBuild;
