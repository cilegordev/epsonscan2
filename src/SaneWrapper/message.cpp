/*  message.c -- consistent error, progress and debugging feedback
 *  Copyright (C) 2008, 2009, 2011  SEIKO EPSON CORPORATION
 *
 *  License: AVASYS PUBLIC LICENSE
 *  Author : AVASYS CORPORATION
 *
 *  This file is part of Image Scan! for Linux.
 *  It is distributed under the terms of the AVASYS PUBLIC LICENSE.
 *
 *  You should have received a verbatim copy of the AVASYS PUBLIC
 *  LICENSE along with the software.
 */

/*! \file
    \brief  Infra-structure to provide consistent backend feedback.

    \todo  Describe purpose of the three message categories and their
           levels.  Also document usage policy and message formatting
           conventions.
 */


#ifdef HAVE_CONFIG_H
#include <config.h>
#endif

#include "message.h"