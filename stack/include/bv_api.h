#include "l2c_int.h"

void bv_l2c_csm_closed(tL2C_CCB* p_ccb, tL2CEVT event, void* p_data);
void bv_l2c_csm_orig_w4_sec_comp(tL2C_CCB* p_ccb, tL2CEVT event,
                                     void* p_data);
void bv_l2c_csm_term_w4_sec_comp(tL2C_CCB* p_ccb, tL2CEVT event,
                                     void* p_data);
void bv_l2c_csm_w4_l2cap_connect_rsp(tL2C_CCB* p_ccb, tL2CEVT event,
                                         void* p_data);
void bv_l2c_csm_w4_l2ca_connect_rsp(tL2C_CCB* p_ccb, tL2CEVT event,
                                        void* p_data);
void bv_l2c_csm_config(tL2C_CCB* p_ccb, tL2CEVT event, void* p_data);
void bv_l2c_csm_open(tL2C_CCB* p_ccb, tL2CEVT event, void* p_data);
void bv_l2c_csm_w4_l2cap_disconnect_rsp(tL2C_CCB* p_ccb, tL2CEVT event,
                                            void* p_data);
void bv_l2c_csm_w4_l2ca_disconnect_rsp(tL2C_CCB* p_ccb, tL2CEVT event,
                                           void* p_data);
