/*  message.h -- consistent error, progress and debugging feedback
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

#include "../Include/Config.h"
#pragma once
#include <../CommonUtility/DbgLog.h>

#define SANE_TRACE_LOG(message, ...) AfxGetLog()->MessageLog(ENUM_LOG_LEVEL::LogLevelTrace,"SANEWrapper" ,__FUNCTION__,__FILE__,__LINE__, message, ##__VA_ARGS__ )