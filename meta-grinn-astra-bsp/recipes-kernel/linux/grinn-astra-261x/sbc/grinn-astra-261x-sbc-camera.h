/* SPDX-License-Identifier: (GPL-2.0-only OR MIT) */
/*
 * Copyright (C) 2026 Grinn sp. z o.o.
 *
 */

#ifndef GRINN_ASTRA_261X_SBC_CAMERA_H
#define GRINN_ASTRA_261X_SBC_CAMERA_H

/* MIPI_I2C_SCL/SDA (GPIO23/GPIO24) */
#define CAM_I2C			i2c2
/* Connector CAM_GPIO0 (GPIO5): module power enable, high = on */
#define CAM_POWER_EN_GPIO	&porta 5

#endif
