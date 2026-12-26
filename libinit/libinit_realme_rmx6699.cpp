/*
 * Copyright (C) 2022-2025 The LineageOS Project
 * Copyright (C) 2025-2026 kmiit (twrp_device_oplus_sm87xx)
 * Copyright (C) 2026 The OrangeFox Recovery Project
 * SPDX-License-Identifier: Apache-2.0
 */

#include <android-base/logging.h>
#include <android-base/parseint.h>
#include <android-base/properties.h>
#define _REALLY_INCLUDE_SYS__SYSTEM_PROPERTIES_H_
#include <sys/_system_properties.h>

#include <cstring>
#include <fs_mgr.h>
#include <string>
#include <unordered_map>

using android::base::GetProperty;
using android::base::ParseInt;
using android::fs_mgr::GetKernelCmdline;

const std::unordered_map<int, std::string> kRegionSuffixMap = {
    {27,    "IN"},
    {55,    "RU"},
    {68,    "EEA"},
    {151,   ""},    // CN
    {161,   "NA"},
    {167,   ""},    // GLO
    {0,     ""},    // Default
};

struct ModelInfo {
    const char* brand;              // ro.product.brand
    const char* device;             // ro.product.device
    const char* manufacturer;       // ro.product.manufacturer
    const char* model;              // ro.product.model
    const char* base_name;          // ro.product.name w/o region suffix
    const char* twversion;          // ro.twrp.device_version
    const char* supportSpr;         // vendor.display.enable_spr
};

// Primary target: realme GT8 CN (project 25600 / RE6400L1 / RMX6699 / OP64E1L1).
// Fallback entry 0 also defaults to RMX6699 so recovery stays identified on this dedicated tree.
const std::unordered_map<int, ModelInfo> kModelInfoMap = {
    {25600, {"realme", "RE6400L1", "realme", "RMX6699", "RMX6699", "Realme_GT_8", "0"}},
    {0,     {"realme", "RE6400L1", "realme", "RMX6699", "RMX6699", "Realme_GT_8", "0"}},
};

void OverrideProperty(const char* name, const char* value) {
    size_t valuelen = strlen(value);

    prop_info* pi = (prop_info*)__system_property_find(name);
    if (pi != nullptr) {
        __system_property_update(pi, value, valuelen);
    } else {
        __system_property_add(name, strlen(name), value, valuelen);
    }
}

void SetupModelProperties(const ModelInfo& info, const std::string& region) {
    std::string name = std::string(info.base_name) + region;
    struct PropPair {
        const char* key;
        const char* value;
    } props[] = {
        {"ro.product.brand",          info.brand},
        {"ro.product.device",         info.device},
        {"ro.product.manufacturer",   info.manufacturer},
        {"ro.product.model",          info.model},
        {"ro.product.name",           name.c_str()},
        {"vendor.display.enable_spr", info.supportSpr},
        {"ro.twrp.device_version",    info.twversion},
        {"ro.build.date.utc",         "0"},
    };
    for (const auto& p : props) {
        OverrideProperty(p.key, p.value);
    }
}

void vendor_load_properties() {
    std::string buf = "0";
    GetKernelCmdline("oplus_region", &buf);

    int region = 0;
    if (!ParseInt(buf, &region)) {
        LOG(WARNING) << "Invalid oplus_region: " << buf << ", using default 0";
        region = 0;
    }

    auto region_suffix_iter = kRegionSuffixMap.find(region);
    if (region_suffix_iter == kRegionSuffixMap.end()) {
        LOG(WARNING) << "Unknown oplus_region: " << region << ", using default";
        region_suffix_iter = kRegionSuffixMap.find(0);
    }

    std::string prj_str = GetProperty("ro.boot.prjname", "25600");
    int prjname = 25600;
    if (!ParseInt(prj_str, &prjname)) {
        LOG(WARNING) << "Invalid ro.boot.prjname: " << prj_str << ", defaulting to 25600 (RMX6699)";
        prjname = 25600;
    }

    auto model_info = kModelInfoMap.find(prjname);
    if (model_info == kModelInfoMap.end()) {
        LOG(WARNING) << "Unexpected prjname: " << prjname << ", using RMX6699 profile";
        model_info = kModelInfoMap.find(0);
    }

    SetupModelProperties(model_info->second, region_suffix_iter->second);

    // realme GT8 (25600) ships NXP StrongBox eSE (ST54SE + nxp-nci); keep it enabled.
    OverrideProperty("twrp.se.no_sb", "false");
}
