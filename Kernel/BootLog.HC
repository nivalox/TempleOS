// Boot Log
// Logcat style boot messages: [secs.ms] L/Tag(core): message
// Colored by level on the raw screen, and kept in a buffer for later.

#help_index "Debugging/Raw Output"

#define BOOT_LOG_SIZE	0x8000

U8 *boot_log_buf=NULL;
I64 boot_log_len=0;

U0 BootLog(I64 level,U8 *tag,U8 *fmt,...)
{// Print one boot line. Level is BL_DEBUG, BL_INFO, BL_WARN or BL_ERR.
  U8 *msg=StrPrintJoin(NULL,fmt,argc,argv),*line;
  I64 old_attr=text.raw_attr,color,ms=cnts.jiffies,len;
  U8 chr;
  switch (level) {
    case BL_DEBUG:
      chr='D';
      color=LTGRAY;
      break;
    case BL_WARN:
      chr='W';
      color=YELLOW;
      break;
    case BL_ERR:
      chr='E';
      color=LTRED;
      break;
    default:
      chr='I';
      color=LTGREEN;
  }
  line=MStrPrint("[%5d.%03d] %c/%-12s(%d): %s\n",
	ms/JIFFY_FREQ,ms%JIFFY_FREQ,chr,tag,Gs->num,msg);
  if (!boot_log_buf && Bt(&sys_run_level,RLf_FULL_HEAPS))
    boot_log_buf=CAlloc(BOOT_LOG_SIZE);
  if (boot_log_buf) {
    len=StrLen(line);
    if (boot_log_len+len<BOOT_LOG_SIZE) {
      MemCpy(boot_log_buf+boot_log_len,line,len+1);
      boot_log_len+=len;
    }
  }
  text.raw_attr=color; // Used by the raw screen
  if (Bt(&sys_run_level,RLf_DOC) && !IsRaw) // Used by DolDoc, hidden if raw
    "$$FG,%d$$%s$$FG$$",color,line;
  else
    "%s",line;
  text.raw_attr=old_attr;
  Free(line);
  Free(msg);
}

U0 BootLogDump()
{// Print everything BootLog() has kept since boot.
  if (boot_log_buf)
    "%s",boot_log_buf;
}
