/*
 * Copyright 1996 Association of Universities for Research In Astronomy, Inc.
 * See the file COPYRIGHT for more details.
 *
 *   FILENAME:
 *   bc635.h
 *
 *   PURPOSE:
 *   Bancomm BC635/637 device driver C interface
 *
 *INDENT-OFF*
 * $Log: bc635.h,v $
 * Revision 1.1  2001/07/10 10:29:44  ajf
 * ajf: Added for the GEM7 release
 *
 * Revision 1.1.1.1  1997/03/11 23:13:52  goodrich
 * Gem4
 *
 * Revision 1.3  1996/12/31 21:12:35  goodrich
 * Gem4
 *
 * Revision 1.2  1996/12/31 00:26:05  goodrich
 * ANSI-fied
 *
 * 01a,20mar95,pbt	Philip Taylor
 * 01b,30dec96,bdg	ANSI-fied
 *
 *INDENT-ON*
 */
 
#ifndef INCbc635h
#define INCbc635h
 
extern void	BCconfigure(const int, const int, const int, const int,
		    const int);
extern int	bc635IntEnable(const unsigned short, const char *);
extern int	bc635_read(double *);
extern int	bc635_write(const unsigned short, const double);
extern void	bcIntConnect(void (*isrproc)(const int n));
extern void	bcIntDisconnect(void);
extern int	bcSendTfp(char *);
extern void	bcSetRTC(void);
extern int	bcSetEpoch (const int);
extern int	bcRegsToTime (double *, unsigned char *);
extern int	bc635_report (int);
extern int	bc635_init (void);
extern int      bcTestCard( void );
extern int      bcGetGpsLeap( void );

#endif /* !INCbc635h */

#if FALSE
/* bc635.h - Bancomm BC635/637 device driver C interface */
/* $Id: bc635.h,v 1.1 2001/07/10 10:29:44 ajf Exp $
*
*       Author:         Philip Taylor
*       Date:           20-3-95
*
* Experimental Physics and Industrial Control System (EPICS)
*
* Developed at the Royal Greenwich Observatory for the Gemini
* 8M Telescopes Project.
*/


void BCconfigure(const int MasterIOC, const int NoLeapSecs, const int intPerSecond, 
const int intPerTick, const int Offset);

int bc635IntEnable(const unsigned short signal, const char *parm);

int bc635_read(double *prval);

int bc635_write(const unsigned short signal, const double value);

void bcIntConnect( void (*isrproc)(const int n));

void bcIntDisconnect();

int bcSendTfp(char *charptr);

void bcSetRTC();

#endif /* FALSE */
