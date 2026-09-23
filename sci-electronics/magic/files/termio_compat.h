#ifndef _TERMIO_COMPAT_H
#define _TERMIO_COMPAT_H

/* Define termio structure for compatibility */
#include <sys/ioctl.h>
#include <termios.h>

/* Define termio structure similar to what would be in termio.h */
struct termio {
    unsigned short c_iflag;     /* input modes */
    unsigned short c_oflag;     /* output modes */
    unsigned short c_cflag;     /* control modes */
    unsigned short c_lflag;     /* line discipline modes */
    unsigned char c_line;       /* line discipline */
    unsigned char c_cc[8];      /* control characters */
};

/* Define the missing constants */
#ifndef TCGETA
#define TCGETA 0x5401
#endif
#ifndef TCSETAF
#define TCSETAF 0x5406
#endif
#ifndef ISIG
#define ISIG 0x001
#endif
#ifndef VMIN
#define VMIN 6
#endif
#ifndef VTIME
#define VTIME 5
#endif
#ifndef VERASE
#define VERASE 2
#endif
#ifndef VKILL
#define VKILL 3
#endif
#ifndef VEOF
#define VEOF 4
#endif
#ifndef VINTR
#define VINTR 0
#endif

#endif
