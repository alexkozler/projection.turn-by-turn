# Lcom/mnsoft/navi/NativeCall;->postMessage(IIILjava/lang/String;)V (from hyundai/genesis/kia_usa_v014_251120)
.method public static postMessage(IIILjava/lang/String;)V
.registers 10
const/16 v3, 0x64
const/4 v4, 0x2
const/4 v5, 0x6
const/4 v0, 0x0
const/4 v1, 0x1
sparse-switch p0, :sswitch_data_e2a
int-to-double v1, p1
int-to-double v3, p2
move v0, p0
move-object v5, p3
invoke-static/range {v0 .. v5}, Lcom/mnsoft/navi/b/k;->a(IDDLjava/lang/String;)V
:cond_10
:goto_10
:sswitch_10
return-void
:sswitch_11
const-string v0, "EVS : send evsVersion to VR"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
if-eqz p3, :cond_48
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "EVS : evsVersion = "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v0, Landroid/content/Intent;
const-string v1, "android.intent.action.VIT_RES_EVSVER"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v1, "evsVer"
invoke-virtual {v0, v1, p3}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
move-result-object v0
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
const-string v0, "EVS : android.intent.action.VIT_RES_VR_EVSVERSION sent."
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
goto :goto_10
:cond_48
const-string v0, "EVS : evsVersion is null."
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
goto :goto_10
:sswitch_4e
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "ICP_SEARCH_DB_COUNT = "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v0, Landroid/content/Intent;
const-string v1, "com.hkmc.intent.action.ACTION_ICP_SEARCH_RESPONSE"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v1, "com.hkmc.navi.EXTRA_COUNT"
invoke-virtual {v0, v1, p1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
move-result-object v0
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
const-string v0, "com.hkmc.intent.action.ACTION_ICP_SEARCH_RESPONSE sent."
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
goto :goto_10
:sswitch_7e
new-instance v2, Ljava/lang/StringBuilder;
invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
const-string v3, "VIT_REQ_NEW_MENU_STATUS ("
invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v2
const-string v3, "), ("
invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v2
const-string v3, ")"
invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v2
invoke-static {v2}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
if-nez p1, :cond_af
if-nez p2, :cond_ad
:goto_a8
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->aB(Z)V
goto/16 :goto_10
:cond_ad
move v0, v1
goto :goto_a8
:cond_af
if-ne p1, v1, :cond_ba
if-nez p2, :cond_b8
:goto_b3
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->aD(Z)V
goto/16 :goto_10
:cond_b8
move v0, v1
goto :goto_b3
:cond_ba
if-ne p1, v4, :cond_c5
if-nez p2, :cond_c3
:goto_be
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->aE(Z)V
goto/16 :goto_10
:cond_c3
move v0, v1
goto :goto_be
:cond_c5
const/4 v2, 0x3
if-ne p1, v2, :cond_10
if-nez p2, :cond_cf
:goto_ca
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->aF(Z)V
goto/16 :goto_10
:cond_cf
move v0, v1
goto :goto_ca
:sswitch_d1
const-string v0, "postMessage(VIT_NATIVE_RENDER_READY_MAIN) - requestDraw MAIN ready !!!!!"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/b/i;->cY()Z
move-result v0
if-eqz v0, :cond_f4
const-string v0, "postMessage(VIT_NATIVE_RENDER_READY_MAIN) It\'s ECO 3.0 - remove progressbar immidiately !"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
:try_start_e1
new-instance v0, Landroid/os/Message;
invoke-direct {v0}, Landroid/os/Message;-><init>()V
const/4 v2, 0x2
iput v2, v0, Landroid/os/Message;->what:I
invoke-static {}, Lcom/mnsoft/navi/NaviApp;->cm()Landroid/os/Handler;
move-result-object v2
invoke-virtual {v2, v0}, Landroid/os/Handler;->sendMessageAtFrontOfQueue(Landroid/os/Message;)Z
const/4 v0, 0x1
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->aT(Z)V
:try_end_f4
.catch Ljava/lang/Exception; {:try_start_e1 .. :try_end_f4} :catch_f9
:cond_f4
:goto_f4
invoke-static {v1}, Lcom/mnsoft/navi/b/i;->aS(Z)V
goto/16 :goto_10
:catch_f9
move-exception v0
new-instance v2, Ljava/lang/StringBuilder;
invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
const-string v3, "postMessage(VIT_NATIVE_RENDER_READY_MAIN) exception = "
invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
goto :goto_f4
:sswitch_111
invoke-static {v1}, Lcom/mnsoft/navi/b/i;->ap(Z)V
goto/16 :goto_10
:sswitch_116
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->ap(Z)V
goto/16 :goto_10
:sswitch_11b
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "postMessage type "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
const-string v1, " wParam "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
const-string v1, " lParam "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
const/16 v0, 0x138
if-ne p0, v0, :cond_14c
invoke-static {p1}, Lcom/mnsoft/navi/b/i;->aa(I)V
:cond_14c
invoke-static {p0, p1, p2}, Lcom/mnsoft/navi/NativeCall;->sendVRMessage(III)V
goto/16 :goto_10
:sswitch_151
const-string v2, "waypoint pass status"
invoke-static {v2}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v2, Ljava/lang/StringBuilder;
invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
const-string v3, "cancel route status = "
invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v2
invoke-static {v2}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v2, Landroid/content/Intent;
const-string v3, "com.mnsoft.navi.waypointpass.cancelroute.status"
invoke-direct {v2, v3}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v3, "status"
if-ne p1, v1, :cond_189
:goto_177
invoke-virtual {v2, v3, v1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Z)Landroid/content/Intent;
move-result-object v0
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendStickyBroadcast(Landroid/content/Intent;)V
const-string v0, "com.mnsoft.navi.waypointpass.cancelroute.status sent."
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
goto/16 :goto_10
:cond_189
move v1, v0
goto :goto_177
:sswitch_18b
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "postMessage type "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
const-string v1, " wParam "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
const-string v1, " lParam "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v0
invoke-static {v0, p1, p2}, Lcom/mnsoft/navi/message/c;->b(Landroid/content/Context;II)V
goto/16 :goto_10
:sswitch_1be
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "postMessage type "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
const-string v1, " wParam "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
const-string v1, " lParam "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
if-eqz p3, :cond_205
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "VIT_RESPONSE_ADDRESS_SEARCH_NA Range : "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
:goto_200
invoke-static {p0, p1, p3}, Lcom/mnsoft/navi/NativeCall;->sendVRMessageSub(IILjava/lang/String;)V
goto/16 :goto_10
:cond_205
const-string v0, "VIT_RESPONSE_ADDRESS_SEARCH_NA Range is null"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
goto :goto_200
:sswitch_20b
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "postMessage type = VIT_VR_RES_W3W_DEMO, wParam = "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
const-string v0, "0"
invoke-static {p0, p1, v0}, Lcom/mnsoft/navi/NativeCall;->sendVRMessageSub(IILjava/lang/String;)V
goto/16 :goto_10
:sswitch_228
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "postMessage type = "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
const-string v1, " wParam = "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
invoke-static {p0, p1, p2}, Lcom/mnsoft/navi/NativeCall;->sendVRMessage(III)V
goto/16 :goto_10
:sswitch_24d
invoke-static {}, Lcom/mnsoft/navi/b/n;->jZ()I
move-result v0
const/16 v1, 0x74
if-ne v0, v1, :cond_25e
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v0
invoke-static {v0, p1}, Lcom/mnsoft/navi/message/c;->a(Landroid/content/Context;I)V
goto/16 :goto_10
:cond_25e
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v0
invoke-static {v0, p1, p2}, Lcom/mnsoft/navi/message/c;->a(Landroid/content/Context;II)V
goto/16 :goto_10
:sswitch_267
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v0
invoke-static {v0, p1, p3}, Lcom/mnsoft/navi/message/c;->b(Landroid/content/Context;ILjava/lang/String;)V
goto/16 :goto_10
:sswitch_270
:try_start_270
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v0
invoke-static {v0, p1, p3}, Lcom/mnsoft/navi/message/c;->a(Landroid/content/Context;ILjava/lang/String;)V
:try_end_277
.catch Ljava/lang/Exception; {:try_start_270 .. :try_end_277} :catch_279
goto/16 :goto_10
:catch_279
move-exception v0
invoke-virtual {v0}, Ljava/lang/Exception;->printStackTrace()V
goto/16 :goto_10
:sswitch_27f
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v0
invoke-static {v0, p1}, Lcom/mnsoft/navi/message/c;->c(Landroid/content/Context;I)V
goto/16 :goto_10
:sswitch_288
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v0
invoke-static {v0, p1}, Lcom/mnsoft/navi/message/c;->b(Landroid/content/Context;I)V
goto/16 :goto_10
:sswitch_291
invoke-static {p1, p2}, Lcom/mnsoft/navi/b/i;->l(II)V
goto/16 :goto_10
:sswitch_296
invoke-static {p1, p2}, Lcom/mnsoft/navi/b/i;->m(II)V
goto/16 :goto_10
:sswitch_29b
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/message/c;->g(Landroid/content/Context;)V
goto/16 :goto_10
:sswitch_2a4
invoke-static {v1}, Lcom/mnsoft/navi/b/i;->s(Z)V
invoke-static {}, Lcom/mnsoft/navi/al;->iU()Lcom/mnsoft/navi/m;
move-result-object v2
if-eqz v2, :cond_2c3
invoke-static {}, Landroid/os/Message;->obtain()Landroid/os/Message;
move-result-object v2
iput v5, v2, Landroid/os/Message;->what:I
iput v0, v2, Landroid/os/Message;->arg1:I
iput v4, v2, Landroid/os/Message;->arg2:I
const-string v3, "VIT_START_ROUTE_SEARCH - set NAVI_ROUTE_STATUS_SEARCHING (2)"
invoke-static {v3}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/al;->iU()Lcom/mnsoft/navi/m;
move-result-object v3
invoke-virtual {v3, v2}, Lcom/mnsoft/navi/m;->sendMessage(Landroid/os/Message;)Z
:cond_2c3
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v2
if-ne p1, v1, :cond_2ce
:goto_2c9
invoke-static {v2, v1}, Lcom/mnsoft/navi/message/c;->a(Landroid/content/Context;Z)V
goto/16 :goto_10
:cond_2ce
move v1, v0
goto :goto_2c9
:sswitch_2d0
const/4 v2, 0x1
sput-boolean v2, Lcom/mnsoft/navi/b/i;->sOwnRoute:Z
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->s(Z)V
invoke-static {}, Lcom/mnsoft/navi/al;->iU()Lcom/mnsoft/navi/m;
move-result-object v2
if-eqz v2, :cond_2ef
invoke-static {}, Landroid/os/Message;->obtain()Landroid/os/Message;
move-result-object v2
iput v5, v2, Landroid/os/Message;->what:I
iput v0, v2, Landroid/os/Message;->arg1:I
iput v1, v2, Landroid/os/Message;->arg2:I
const-string v0, "VIT_END_ROUTESEARCH - set NAVI_ROUTE_STATUS_EXIST(1)"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/al;->iU()Lcom/mnsoft/navi/m;
move-result-object v0
invoke-virtual {v0, v2}, Lcom/mnsoft/navi/m;->sendMessage(Landroid/os/Message;)Z
:cond_2ef
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/message/c;->e(Landroid/content/Context;)V
goto/16 :goto_10
:sswitch_2f8
new-instance v2, Landroid/content/Intent;
const-string v3, "com.mnsoft.navi.action.Route_Guide_Status"
invoke-direct {v2, v3}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v3, "ROUTE_GUIDE_STATE"
const/4 v4, 0x3
invoke-virtual {v2, v3, v4}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
move-result-object v2
const-string v3, "IS_BOOT"
invoke-static {}, Lcom/mnsoft/navi/b/i;->dD()Z
move-result v4
if-ne v4, v1, :cond_320
:goto_30e
invoke-virtual {v2, v3, v1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
move-result-object v0
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendStickyBroadcast(Landroid/content/Intent;)V
const-string v0, "VIT_SELECT_ROUTE_EXIST-Native Route Select."
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
goto/16 :goto_10
:cond_320
move v1, v0
goto :goto_30e
:sswitch_322
if-ne p1, v1, :cond_373
invoke-static {}, Lcom/mnsoft/navi/b/n;->jZ()I
move-result v2
if-eq v2, v3, :cond_332
invoke-static {v1}, Lcom/mnsoft/navi/b/i;->ad(Z)V
const-string v2, "Forcing set Navi Sound on"
invoke-static {v2}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
:cond_332
new-instance v2, Landroid/content/Intent;
const-string v3, "com.mnsoft.navi.action.Route_Guide_Status"
invoke-direct {v2, v3}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v3, "ROUTE_GUIDE_STATE"
invoke-virtual {v2, v3, v1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
move-result-object v3
const-string v4, "IS_BOOT"
invoke-static {}, Lcom/mnsoft/navi/b/i;->dD()Z
move-result v2
if-ne v2, v1, :cond_371
move v2, v1
:goto_348
invoke-virtual {v3, v4, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
move-result-object v2
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v3
invoke-virtual {v3, v2}, Landroid/content/Context;->sendStickyBroadcast(Landroid/content/Intent;)V
invoke-static {}, Lcom/mnsoft/navi/al;->iU()Lcom/mnsoft/navi/m;
move-result-object v2
if-eqz v2, :cond_10
invoke-static {}, Landroid/os/Message;->obtain()Landroid/os/Message;
move-result-object v2
iput v5, v2, Landroid/os/Message;->what:I
iput v0, v2, Landroid/os/Message;->arg1:I
iput v1, v2, Landroid/os/Message;->arg2:I
const-string v0, "VIT_ROUTE_EXIST_STATE - set NAVI_ROUTE_STATUS_EXIST(1)"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/al;->iU()Lcom/mnsoft/navi/m;
move-result-object v0
invoke-virtual {v0, v2}, Lcom/mnsoft/navi/m;->sendMessage(Landroid/os/Message;)Z
goto/16 :goto_10
:cond_371
move v2, v0
goto :goto_348
:cond_373
const/4 v2, 0x0
sput-boolean v2, Lcom/mnsoft/navi/b/i;->sOwnRoute:Z
new-instance v2, Landroid/content/Intent;
const-string v3, "com.mnsoft.navi.action.Route_Guide_Status"
invoke-direct {v2, v3}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v3, "ROUTE_GUIDE_STATE"
invoke-virtual {v2, v3, v0}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
move-result-object v2
const-string v3, "IS_BOOT"
invoke-static {}, Lcom/mnsoft/navi/b/i;->dD()Z
move-result v4
if-ne v4, v1, :cond_3b1
:goto_388
invoke-virtual {v2, v3, v1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
move-result-object v1
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v2
invoke-virtual {v2, v1}, Landroid/content/Context;->sendStickyBroadcast(Landroid/content/Intent;)V
invoke-static {}, Lcom/mnsoft/navi/al;->iU()Lcom/mnsoft/navi/m;
move-result-object v1
if-eqz v1, :cond_10
invoke-static {}, Landroid/os/Message;->obtain()Landroid/os/Message;
move-result-object v1
iput v5, v1, Landroid/os/Message;->what:I
iput v0, v1, Landroid/os/Message;->arg1:I
iput v0, v1, Landroid/os/Message;->arg2:I
const-string v0, "VIT_ROUTE_EXIST_STATE - set NAVI_ROUTE_STATUS_NONE(0)"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/al;->iU()Lcom/mnsoft/navi/m;
move-result-object v0
invoke-virtual {v0, v1}, Lcom/mnsoft/navi/m;->sendMessage(Landroid/os/Message;)Z
goto/16 :goto_10
:cond_3b1
move v1, v0
goto :goto_388
:sswitch_3b3
invoke-static {p1}, Lcom/mnsoft/navi/b/i;->ac(I)V
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v0
invoke-static {v0, p1}, Lcom/mnsoft/navi/message/c;->h(Landroid/content/Context;I)V
goto/16 :goto_10
:sswitch_3bf
const-string v0, "VIT_Noti_SimulStatus"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
invoke-static {p1}, Lcom/mnsoft/navi/NativeCall;->sendStatus(I)V
goto/16 :goto_10
:sswitch_3c9
const-string v0, "VIT_Noti_CarInfo"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
invoke-static {p1, p2}, Lcom/mnsoft/navi/NativeCall;->sendRevSpeed(II)V
goto/16 :goto_10
:sswitch_3d3
const-string v0, "VIT_Noti_TpegTmc"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
invoke-static {p1, p2}, Lcom/mnsoft/navi/NativeCall;->sendTpegTmcValid(II)V
goto/16 :goto_10
:sswitch_3dd
const-string v0, "VIT_Noti_Set_Info"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
goto/16 :goto_10
:sswitch_3e4
const-string v0, "VIT_Noti_GPS_Sense"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
invoke-static {p1, p2}, Lcom/mnsoft/navi/NativeCall;->sendGpsSense(II)V
goto/16 :goto_10
:sswitch_3ee
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "GPS_CONNECT - value = "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
invoke-static {p1}, Lcom/mnsoft/navi/b/i;->ap(I)V
goto/16 :goto_10
:sswitch_409
new-instance v2, Ljava/lang/StringBuilder;
invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
const-string v3, "AutoFactoryTest : Gyro Result - "
invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v2
const-string v3, " accelometer Result - "
invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v2
invoke-static {v2}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
if-ne p1, v1, :cond_437
move v2, v1
:goto_42c
if-ne p2, v1, :cond_439
:goto_42e
invoke-static {}, Lcom/mnsoft/navi/ab;->gX()Lcom/hkmc/factory/FactoryManager;
move-result-object v0
invoke-virtual {v0, v2, v1}, Lcom/hkmc/factory/FactoryManager;->responseNaviGyroResult(ZZ)V
goto/16 :goto_10
:cond_437
move v2, v0
goto :goto_42c
:cond_439
move v1, v0
goto :goto_42e
:sswitch_43b
invoke-static {}, Lcom/mnsoft/navi/ab;->gX()Lcom/hkmc/factory/FactoryManager;
move-result-object v0
invoke-virtual {v0, p1}, Lcom/hkmc/factory/FactoryManager;->responseNaviVoice(I)V
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "AutoFactory TTS response value = "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
goto/16 :goto_10
:sswitch_45a
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v0
invoke-static {v0, p1}, Lcom/mnsoft/navi/message/c;->f(Landroid/content/Context;I)V
goto/16 :goto_10
:sswitch_463
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v0
invoke-static {v0, p1}, Lcom/mnsoft/navi/message/c;->i(Landroid/content/Context;I)V
goto/16 :goto_10
:sswitch_46c
new-instance v2, Ljava/lang/StringBuilder;
invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
const-string v3, "MAX ZOOM STATE = "
invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v2
invoke-static {v2}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
if-ne p1, v1, :cond_489
:goto_484
invoke-static {v1}, Lcom/mnsoft/navi/b/i;->v(Z)V
goto/16 :goto_10
:cond_489
move v1, v0
goto :goto_484
:sswitch_48b
new-instance v2, Ljava/lang/StringBuilder;
invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
const-string v3, "MIN ZOOM STATE = "
invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v2
invoke-static {v2}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
if-ne p1, v1, :cond_4a8
:goto_4a3
invoke-static {v1}, Lcom/mnsoft/navi/b/i;->w(Z)V
goto/16 :goto_10
:cond_4a8
move v1, v0
goto :goto_4a3
:sswitch_4aa
const-string v0, "Native->system(tmu) Destination Shared"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v0, Landroid/content/Intent;
const-string v1, "com.hkmc.intent.action.LAUNCH_APPLICATION"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v1, "global.mode"
const/16 v2, 0xd9
invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
goto/16 :goto_10
:sswitch_4c6
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "Native->system(tmu) Destination Shared2. URL = "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/b/n;->jZ()I
move-result v0
if-ne v0, v3, :cond_508
const-string v0, "LSC"
invoke-static {v0}, Lcom/mnsoft/navi/b/b/m;->ai(Ljava/lang/String;)Z
move-result v0
if-eqz v0, :cond_10
new-instance v0, Landroid/content/Intent;
const-string v1, "com.hkmc.intent.action.LAUNCH_APPLICATION"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v1, "global.mode"
const/16 v2, 0xd9
invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
if-eqz p3, :cond_4ff
const-string v1, "com.hkmc.telematics.gis.extra.SERVICE_URI"
invoke-virtual {v0, v1, p3}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
:cond_4ff
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
goto/16 :goto_10
:cond_508
new-instance v0, Landroid/content/Intent;
const-string v1, "com.hkmc.intent.action.LAUNCH_APPLICATION"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v1, "global.mode"
const/16 v2, 0xd9
invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
if-eqz p3, :cond_51d
const-string v1, "com.hkmc.telematics.gis.extra.SERVICE_URI"
invoke-virtual {v0, v1, p3}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
:cond_51d
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
goto/16 :goto_10
:sswitch_526
new-instance v2, Ljava/lang/StringBuilder;
invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
const-string v3, "Native->system(tmu) Destination State = "
invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v2
invoke-static {v2}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v2, Landroid/content/Intent;
const-string v3, "com.mnsoft.navi.action.Route_Guide_NewStatus"
invoke-direct {v2, v3}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v3, "ROUTE_GUIDE_NewSTATE"
invoke-virtual {v2, v3, p1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v3
invoke-virtual {v3, v2}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getStepOfSpecJNI()I
move-result v2
const/4 v3, 0x4
if-lt v2, v3, :cond_10
new-instance v2, Ljava/lang/StringBuilder;
invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
const-string v3, "Native->system(tmu) Destination Set = "
invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v2
invoke-static {v2}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v2, Landroid/content/Intent;
const-string v3, "com.mnsoft.navi.action.Route_Guide_Set"
invoke-direct {v2, v3}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
if-ne p1, v1, :cond_583
const-string v1, "ROUTE_GUIDE_SET"
invoke-virtual {v2, v1, v0}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
:goto_57a
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v0
invoke-virtual {v0, v2}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
goto/16 :goto_10
:cond_583
const-string v0, "ROUTE_GUIDE_SET"
invoke-virtual {v2, v0, v1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
goto :goto_57a
:sswitch_589
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "Native->system(tmu) LS3 Request Settings Screen Move ID = "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
const-string v1, " / info = "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v0, Landroid/content/Intent;
const-string v1, "com.mnsoft.navi.REQUEST_LS3_SETTINGS_SCREEN"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v1, "registpoint"
invoke-virtual {v0, v1, p1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
const-string v1, "info"
invoke-virtual {v0, v1, p3}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
goto/16 :goto_10
:sswitch_5c3
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v2, "Native->system Move to UPF_SETTING_SCREEN Go wParam = "
invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
if-nez p1, :cond_5eb
new-instance v0, Landroid/content/Intent;
const-string v1, "com.mobis.systemui.avnstatusbar.PROFILE_CLICKED"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
goto/16 :goto_10
:cond_5eb
if-ne p1, v1, :cond_10
invoke-static {}, Lcom/mnsoft/navi/b/n;->jZ()I
move-result v0
if-ne v0, v3, :cond_630
invoke-static {}, Lcom/mnsoft/navi/b/i;->getStepOfSpecValue()I
move-result v0
const/16 v1, 0x2d
if-lt v0, v1, :cond_630
:try_start_5fb
const-string v0, "send start START_CCS_LINK_ACCOUNT intent"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v0, Landroid/content/Intent;
invoke-direct {v0}, Landroid/content/Intent;-><init>()V
const-string v1, "com.hkmc.system.app.userprofile.intent.action.START_CCS_LINK_ACCOUNT"
invoke-virtual {v0, v1}, Landroid/content/Intent;->setAction(Ljava/lang/String;)Landroid/content/Intent;
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
:try_end_611
.catch Ljava/lang/Exception; {:try_start_5fb .. :try_end_611} :catch_613
goto/16 :goto_10
:catch_613
move-exception v0
new-instance v1, Ljava/lang/StringBuilder;
invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
const-string v2, "START_CCS_LINK_ACCOUNT Exception : "
invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v1
invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;
move-result-object v0
invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->x(Ljava/lang/String;)V
goto/16 :goto_10
:cond_630
:try_start_630
new-instance v0, Landroid/content/Intent;
invoke-direct {v0}, Landroid/content/Intent;-><init>()V
const-string v1, "com.hkmc.telematics.apps.Vrm.main"
const-string v2, "com.hkmc.telematics.apps.Vrm.userprofile.ui.LinkProfileActivity"
invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->setClassName(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
const/high16 v1, 0x30000000
invoke-virtual {v0, v1}, Landroid/content/Intent;->setFlags(I)Landroid/content/Intent;
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->startActivity(Landroid/content/Intent;)V
:try_end_648
.catch Ljava/lang/Exception; {:try_start_630 .. :try_end_648} :catch_64a
goto/16 :goto_10
:catch_64a
move-exception v0
new-instance v1, Ljava/lang/StringBuilder;
invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
const-string v2, "LinkProfileActivity startActivity occurs Exception : "
invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v1
invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;
move-result-object v0
invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->x(Ljava/lang/String;)V
goto/16 :goto_10
:sswitch_667
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getStepOfSpecJNI()I
move-result v0
const/4 v1, 0x4
if-lt v0, v1, :cond_6e4
const-string v0, "/view/usermanual"
invoke-virtual {p3, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
move-result v0
if-nez v0, :cond_6e4
const-string v0, "/view/payment/parking"
invoke-virtual {p3, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
move-result v0
if-nez v0, :cond_6e4
const-string v0, "/view/purchaseHistory"
invoke-virtual {p3, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
move-result v0
if-nez v0, :cond_6e4
const-string v0, "/view/payment"
new-instance v1, Ljava/lang/StringBuilder;
invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
const-string v2, "Native->system(tmu) Move to TMU_GCAR_PAY Gas/Electric Staion Screen Go URI = "
invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v1
invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v1
const-string v2, " requestType = "
invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v1
invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v1
invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v1
invoke-static {v1}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v1, Ljava/lang/StringBuilder;
invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
const-string v2, "Native->system(tmu) Move to TMU_GCAR_PAY Gas/Electric Staion Screen Go evChargingSpeedAll = "
invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v1
invoke-virtual {v1, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v1
invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v1
invoke-static {v1}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v1, Landroid/content/Intent;
const-string v2, "com.hkmc.intent.action.LAUNCH_APPLICATION"
invoke-direct {v1, v2}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v2, "global.mode"
const/16 v3, 0xde
invoke-virtual {v1, v2, v3}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
const-string v2, "com.hkmc.telematics.gis.extra.SERVICE_URI"
invoke-virtual {v1, v2, v0}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
const-string v0, "com.hkmc.telematics.gis.extra.requestType"
invoke-virtual {v1, v0, p1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
const-string v0, "com.hkmc.telematics.gis.extra.evChargingSpeed"
invoke-virtual {v1, v0, p3}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v0
invoke-virtual {v0, v1}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
goto/16 :goto_10
:cond_6e4
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "Native->system(tmu) Move to TMU_GCAR_PAY GasStaion Screen Go URI = "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v0, Landroid/content/Intent;
const-string v1, "com.hkmc.intent.action.LAUNCH_APPLICATION"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v1, "global.mode"
const/16 v2, 0xde
invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
const-string v1, "com.hkmc.telematics.gis.extra.SERVICE_URI"
invoke-virtual {v0, v1, p3}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
goto/16 :goto_10
:sswitch_716
invoke-static {}, Lcom/mnsoft/navi/b/i;->dx()Z
move-result v0
if-nez v0, :cond_10
const-string v0, "Navi -> Req Split Scr Show!"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v0, Landroid/content/Intent;
const-string v1, "com.mobis.intent.action.SPLIT_SCREEN_SHOW"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v1, "class_name"
const-string v2, "com.mnsoft.navi.NaviApp"
invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
move-result-object v0
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
goto/16 :goto_10
:sswitch_739
const-string v0, "Navi -> Req Split Scr Hide!"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v0, Landroid/content/Intent;
const-string v1, "com.mobis.intent.action.SPLIT_SCREEN_HIDE"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
goto/16 :goto_10
:sswitch_74e
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "requested to show VR Screen -> "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v0, Landroid/content/Intent;
const-string v1, "android.intent.action.VIT_REQ_VOICE_RECOGNITION_START"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v1, "LOCAL_SCREEN"
invoke-virtual {v0, v1, p3}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
move-result-object v0
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
goto/16 :goto_10
:sswitch_77a
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "Native->system Navi Export State = "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v0, Landroid/content/Intent;
const-string v1, "com.mnsoft.navi.action.NaviUsbExportState"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v1, "state"
invoke-virtual {v0, v1, p1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
goto/16 :goto_10
:sswitch_7a5
new-instance v2, Ljava/lang/StringBuilder;
invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
const-string v3, "MultiTouch spec status = "
invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v2
invoke-static {v2}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
if-ne p1, v1, :cond_7c2
invoke-static {v1}, Lcom/mnsoft/navi/b/i;->at(Z)V
goto/16 :goto_10
:cond_7c2
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->at(Z)V
goto/16 :goto_10
:sswitch_7c7
const-string v0, "Native->system(tmu) SEND_TO_CAR_POILIST GO"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v0, Landroid/content/Intent;
const-string v1, "com.hkmc.intent.action.LAUNCH_APPLICATION"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v1, "global.mode"
const/16 v2, 0xc6
invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
goto/16 :goto_10
:sswitch_7e3
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "Native->system(mymenu) OEM Navi Route Start/End = "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v0, Landroid/content/Intent;
const-string v1, "com.mnsoft.navi.action.RouteSearchState"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v1, "state"
invoke-virtual {v0, v1, p1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
goto/16 :goto_10
:sswitch_80e
new-instance v2, Ljava/lang/StringBuilder;
invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
const-string v3, "VIT_NOTI_EV_DIST_VIEW_IN_OUT = "
invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v2
invoke-static {v2}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
if-ne p1, v1, :cond_82e
invoke-static {v1}, Lcom/mnsoft/navi/b/i;->av(Z)V
invoke-static {v1}, Lcom/mnsoft/navi/b/i;->ai(Z)V
goto/16 :goto_10
:cond_82e
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->av(Z)V
goto/16 :goto_10
:sswitch_833
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "VIT_NOTI_TPEG_CAPITAL_LOCAL_STATE = "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v0, Landroid/content/Intent;
const-string v1, "com.android.trafficinformationservice.action.SET_LOCATION"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v1, "com.android.trafficinformationservice.extra.REGION_CODE"
invoke-virtual {v0, v1, p1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
goto/16 :goto_10
:sswitch_85e
new-instance v2, Ljava/lang/StringBuilder;
invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
const-string v3, "VIT_NOTI_NAVIMENU_IN_OUT = "
invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v2
invoke-static {v2}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
if-ne p1, v1, :cond_87b
invoke-static {v1}, Lcom/mnsoft/navi/b/i;->ax(Z)V
goto/16 :goto_10
:cond_87b
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->ax(Z)V
goto/16 :goto_10
:sswitch_880
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v2, "VIT_NOTI_STATUSBAR_MENU_BTN_STATE = "
invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/NaviApp;->cm()Landroid/os/Handler;
move-result-object v0
if-nez v0, :cond_8a3
const-string v0, "VIT_NOTI_STATUSBAR_MENU_BTN_STATE handler is null !"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
goto/16 :goto_10
:cond_8a3
if-ne p1, v1, :cond_8b0
invoke-static {}, Lcom/mnsoft/navi/NaviApp;->cm()Landroid/os/Handler;
move-result-object v0
const/16 v1, 0x18
invoke-virtual {v0, v1}, Landroid/os/Handler;->sendEmptyMessage(I)Z
goto/16 :goto_10
:cond_8b0
invoke-static {}, Lcom/mnsoft/navi/NaviApp;->cm()Landroid/os/Handler;
move-result-object v0
const/16 v1, 0x17
invoke-virtual {v0, v1}, Landroid/os/Handler;->sendEmptyMessage(I)Z
goto/16 :goto_10
:sswitch_8bb
new-instance v2, Ljava/lang/StringBuilder;
invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
const-string v3, "VIT_NOTI_STATUSBAR_DROPDOWN_SS_BTN_STATE = "
invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v2
invoke-static {v2}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
if-ne p1, v1, :cond_8d8
invoke-static {v1}, Lcom/mnsoft/navi/b/i;->aA(Z)V
goto/16 :goto_10
:cond_8d8
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->aA(Z)V
goto/16 :goto_10
:sswitch_8dd
new-instance v2, Ljava/lang/StringBuilder;
invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
const-string v3, "VIT_NOTI_OPTIONMENU_SOURCE_OF_INFO = "
invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v2
invoke-static {v2}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
if-ne p1, v1, :cond_8fa
invoke-static {v1}, Lcom/mnsoft/navi/b/i;->aC(Z)V
goto/16 :goto_10
:cond_8fa
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->aC(Z)V
goto/16 :goto_10
:sswitch_8ff
new-instance v2, Ljava/lang/StringBuilder;
invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
const-string v3, "VIT_NOTI_OPTIONMENU_WEP_MANUAL = "
invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v2
invoke-static {v2}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
if-ne p1, v1, :cond_91c
invoke-static {v1}, Lcom/mnsoft/navi/b/i;->ay(Z)V
goto/16 :goto_10
:cond_91c
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->ay(Z)V
goto/16 :goto_10
:sswitch_921
new-instance v2, Ljava/lang/StringBuilder;
invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
const-string v3, "VIT_NOTIFY_SS_CHECKMENU_VIEW_STATE = "
invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v2
const-string v3, " / lParam = "
invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v2
invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v2
invoke-static {v2}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
if-ne p1, v1, :cond_959
invoke-static {v1}, Lcom/mnsoft/navi/b/i;->aA(Z)V
:goto_946
if-ne p2, v1, :cond_95d
invoke-static {}, Lcom/mnsoft/navi/NaviApp;->cm()Landroid/os/Handler;
move-result-object v0
if-eqz v0, :cond_10
invoke-static {}, Lcom/mnsoft/navi/NaviApp;->cm()Landroid/os/Handler;
move-result-object v0
const/16 v1, 0x18
invoke-virtual {v0, v1}, Landroid/os/Handler;->sendEmptyMessage(I)Z
goto/16 :goto_10
:cond_959
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->aA(Z)V
goto :goto_946
:cond_95d
invoke-static {}, Lcom/mnsoft/navi/NaviApp;->cm()Landroid/os/Handler;
move-result-object v0
if-eqz v0, :cond_10
invoke-static {}, Lcom/mnsoft/navi/NaviApp;->cm()Landroid/os/Handler;
move-result-object v0
const/16 v1, 0x17
invoke-virtual {v0, v1}, Landroid/os/Handler;->sendEmptyMessage(I)Z
goto/16 :goto_10
:sswitch_96e
invoke-static {}, Lcom/mnsoft/navi/b/n;->jZ()I
move-result v0
const/16 v2, 0x69
if-ne v0, v2, :cond_9b4
invoke-static {}, Lcom/mnsoft/navi/b/i;->en()Z
move-result v0
if-eqz v0, :cond_990
invoke-static {}, Lcom/mnsoft/navi/b/i;->ek()I
move-result v0
if-ne v0, v1, :cond_9a5
const-string v0, "request statusbar > sos btn disable when going ECALL Screen by map screen (only MES)"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/NaviApp;->cm()Landroid/os/Handler;
move-result-object v0
const/16 v1, 0x1a
invoke-virtual {v0, v1}, Landroid/os/Handler;->sendEmptyMessage(I)Z
:cond_990
:goto_990
const-string v0, "request ECALL Screen (only MES)"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v0, Landroid/content/Intent;
const-string v1, "com.hkmc.intent.action.SCREEN_SOS_SHOW"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
goto/16 :goto_10
:cond_9a5
const-string v0, "request statusbar > sos btn disable when going ECALL Screen by menu screen (only MES)"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/NaviApp;->cm()Landroid/os/Handler;
move-result-object v0
const/16 v1, 0x19
invoke-virtual {v0, v1}, Landroid/os/Handler;->sendEmptyMessage(I)Z
goto :goto_990
:cond_9b4
const-string v0, "request SOS Screen"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v0, Landroid/content/Intent;
const-string v1, "com.hkmc.intent.action.SCREEN_SOS_SHOW"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
goto/16 :goto_10
:sswitch_9c9
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "request StatusBar Dimming = "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
if-nez p1, :cond_9f2
invoke-static {}, Lcom/mnsoft/navi/NaviApp;->cm()Landroid/os/Handler;
move-result-object v0
if-eqz v0, :cond_10
invoke-static {}, Lcom/mnsoft/navi/NaviApp;->cm()Landroid/os/Handler;
move-result-object v0
const/16 v1, 0x13
invoke-virtual {v0, v1}, Landroid/os/Handler;->sendEmptyMessage(I)Z
goto/16 :goto_10
:cond_9f2
invoke-static {}, Lcom/mnsoft/navi/NaviApp;->cm()Landroid/os/Handler;
move-result-object v0
if-eqz v0, :cond_10
invoke-static {}, Lcom/mnsoft/navi/NaviApp;->cm()Landroid/os/Handler;
move-result-object v0
const/16 v1, 0x12
invoke-virtual {v0, v1}, Landroid/os/Handler;->sendEmptyMessage(I)Z
goto/16 :goto_10
:sswitch_a03
if-ne p1, v1, :cond_a1a
const-string v0, "Navi -> Req Split Button Show !"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v0, Landroid/content/Intent;
const-string v1, "com.mobis.intent.action.SPLIT_BUTTON_SHOW"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
goto/16 :goto_10
:cond_a1a
if-nez p1, :cond_10
const-string v0, "Navi -> Req Split Button Hide !"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v0, Landroid/content/Intent;
const-string v1, "com.mobis.intent.action.SPLIT_BUTTON_HIDE"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
goto/16 :goto_10
:sswitch_a31
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "Navi -> Weather App, VIT_RESPONSE_ADMINCODE current_admincode = "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
const-string v1, " / destination_admincode = "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v0, Landroid/content/Intent;
const-string v1, "android.intent.action.VIT_RESPONSE_ADMIN_CODE"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v1, "current_admincode"
invoke-virtual {v0, v1, p1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
const-string v1, "destination_admincode"
invoke-virtual {v0, v1, p2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
if-eqz p3, :cond_a7f
const-string v1, "city_name"
invoke-virtual {v0, v1, p3}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
new-instance v1, Ljava/lang/StringBuilder;
invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
const-string v2, "city_name : "
invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v1
invoke-virtual {v1, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v1
invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v1
invoke-static {v1}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
:cond_a7f
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendStickyBroadcast(Landroid/content/Intent;)V
goto/16 :goto_10
:sswitch_a88
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "(wide) VIT_REQ_KEYBOARD_TYPE, req keyboard = "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
invoke-static {p1}, Lcom/mnsoft/navi/b/i;->au(I)I
move-result v3
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "(wide) VIT_REQ_KEYBOARD_TYPE, req keypad type = "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
const/16 v0, 0x52
int-to-double v1, p1
int-to-double v3, v3
const/4 v5, 0x0
invoke-static/range {v0 .. v5}, Lcom/mnsoft/navi/NativeCall;->nativePostMessage(IDDLjava/lang/String;)V
goto/16 :goto_10
:sswitch_ac2
new-instance v0, Landroid/content/Intent;
const-string v1, "com.mnsoft.navi.map.country_code"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v1, "value"
invoke-virtual {v0, v1, p1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendStickyBroadcast(Landroid/content/Intent;)V
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "send sticky intent - com.mnsoft.navi.map.country_code = "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
goto/16 :goto_10
:sswitch_aed
new-instance v0, Landroid/content/Intent;
const-string v1, "com.mnsoft.navi.new_mymenu.updateDB"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
const-string v0, "send Intent. updated MyMenu DB Table"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
goto/16 :goto_10
:sswitch_b02
new-instance v0, Landroid/content/Intent;
const-string v1, "com.mnsoft.navi.notify.official.countrycode"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v1, "Status"
invoke-virtual {v0, v1, p1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
const-string v1, "Country"
invoke-virtual {v0, v1, p3}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "send CountryCode - Status : "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
const-string v1, "  Country : "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
goto/16 :goto_10
:sswitch_b3c
new-instance v0, Landroid/content/Intent;
const-string v1, "com.mnsoft.navi.sqlite.destination.update"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
const-string v0, "notify - com.mnsoft.navi.sqlite.destination.update"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
goto/16 :goto_10
:sswitch_b51
const-string v0, "Kill Self Navi Process"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
invoke-static {}, Landroid/os/Process;->myPid()I
move-result v0
invoke-static {v0}, Landroid/os/Process;->killProcess(I)V
goto/16 :goto_10
:sswitch_b5f
new-instance v0, Landroid/content/Intent;
const-string v1, "com.mnsoft.navi.action.NaviAddressDispSettings"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v1, "value"
invoke-virtual {v0, v1, p1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendStickyBroadcast(Landroid/content/Intent;)V
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "send NaviAddressDispSettings - value : "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
goto/16 :goto_10
:sswitch_b8a
const-string v0, "VIT_NOTIFY_TMU_PRIVACY_POPUP_REQUEST(5300) Privacy Popup Show Request -> Tmu App"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
:try_start_b8f
new-instance v0, Landroid/content/Intent;
const-string v1, "com.hkmc.telematics.apps.Vrm.settings.ui.VasActivationPopUp"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const/high16 v1, 0x10000000
invoke-virtual {v0, v1}, Landroid/content/Intent;->setFlags(I)Landroid/content/Intent;
invoke-static {}, Lcom/mnsoft/navi/NaviService;->z()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->startActivity(Landroid/content/Intent;)V
:try_end_ba2
.catch Ljava/lang/Exception; {:try_start_b8f .. :try_end_ba2} :catch_ba4
goto/16 :goto_10
:catch_ba4
move-exception v0
new-instance v1, Ljava/lang/StringBuilder;
invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
const-string v2, "VasActivationPopUp occurs Exception : "
invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v1
invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;
move-result-object v0
invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->x(Ljava/lang/String;)V
goto/16 :goto_10
:sswitch_bc1
const-string v0, "VIT_NOTIFY_TMU_PRIVACY_NATIVE_POPUP_AGREE(5302) Privacy Popup Agree State -> Tmu App"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
:try_start_bc6
new-instance v0, Landroid/content/Intent;
const-string v1, "com.hkmc.telematics.service.intent.action.agree_privacy"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v1, "from"
const-string v2, "NAVI"
invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
:try_end_bdb
.catch Ljava/lang/Exception; {:try_start_bc6 .. :try_end_bdb} :catch_bdd
goto/16 :goto_10
:catch_bdd
move-exception v0
new-instance v1, Ljava/lang/StringBuilder;
invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
const-string v2, "PrivacyAgree startService occurs Exception : "
invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v1
invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;
move-result-object v0
invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->x(Ljava/lang/String;)V
goto/16 :goto_10
:sswitch_bfa
:try_start_bfa
const-string v0, "VIT_REQ_WEATHER_INFO(5303) req weather info to system(weather app)."
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v0, Landroid/content/Intent;
const-string v1, "com.hkmc.intent.action.request_weather_from_navi"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
:try_end_c0d
.catch Ljava/lang/Exception; {:try_start_bfa .. :try_end_c0d} :catch_c0f
goto/16 :goto_10
:catch_c0f
move-exception v0
new-instance v1, Ljava/lang/StringBuilder;
invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
const-string v2, "req weather info to system - occurs Exception : "
invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v1
invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;
move-result-object v0
invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->x(Ljava/lang/String;)V
goto/16 :goto_10
:sswitch_c2c
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "Send Road Link ID : "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v0, Landroid/content/Intent;
const-string v1, "com.mnsoft.navi.intent.action.road.linkid"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v1, "com.mnsoft.navi.intent.action.road.linkid.extra"
invoke-virtual {v0, v1, p3}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
goto/16 :goto_10
:sswitch_c57
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "Send POTA FilePath-GSensorData : "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v0, Landroid/content/Intent;
const-string v1, "com.mnsoft.navi.intent.action.gsensor_signal_info"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v1, "com.mnsoft.navi.intent.extra.avnt_gsensor_signal_infos"
invoke-virtual {v0, v1, p3}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
goto/16 :goto_10
:sswitch_c82
new-instance v0, Landroid/content/Intent;
const-string v1, "com.hkmc.telematics.service.action.START_ACTIVATION"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
const-string v0, "Request Navi -> TMUActivationQRcode ScreenMove! Send -> com.hkmc.telematics.service.action.START_ACTIVATION "
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
goto/16 :goto_10
:sswitch_c97
const-string v0, "VIT_REQ_SYSTEM_USER_UPDATE_DATE(5315)."
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/message/c;->h(Landroid/content/Context;)V
goto/16 :goto_10
:sswitch_ca5
const-string v0, "VIT_REQ_NEW_SYSTEM_SW_IN_SUP(5317)."
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/message/c;->i(Landroid/content/Context;)V
goto/16 :goto_10
:sswitch_cb3
new-instance v0, Landroid/content/Intent;
const-string v1, "com.mnsoft.navi.ssview.map.status"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
const-string v1, "status"
invoke-virtual {v0, v1, p1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;I)Landroid/content/Intent;
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendStickyBroadcast(Landroid/content/Intent;)V
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v1, "Send intent SSview status = "
invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
goto/16 :goto_10
:sswitch_cde
const-string v0, "Request Settings Search Screen Move !"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->A(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v0
new-instance v1, Landroid/content/Intent;
invoke-direct {v1}, Landroid/content/Intent;-><init>()V
const-string v2, "com.mobis.intent.action.SSEARCH_SCREEN"
invoke-virtual {v1, v2}, Landroid/content/Intent;->setAction(Ljava/lang/String;)Landroid/content/Intent;
move-result-object v1
invoke-virtual {v0, v1}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
goto/16 :goto_10
:sswitch_cf7
:try_start_cf7
const-string v0, "Request OFFLINE MODE Screen Move !"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->A(Ljava/lang/String;)V
new-instance v0, Landroid/content/Intent;
invoke-direct {v0}, Landroid/content/Intent;-><init>()V
const-string v1, "com.hkmc.telematics.apps.Vrm.main"
const-string v2, "com.hkmc.telematics.apps.Vrm.settings.ui.SG.OfflineModeSG"
invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->setClassName(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
const/high16 v1, 0x10000000
invoke-virtual {v0, v1}, Landroid/content/Intent;->setFlags(I)Landroid/content/Intent;
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->startActivity(Landroid/content/Intent;)V
:try_end_d14
.catch Ljava/lang/Exception; {:try_start_cf7 .. :try_end_d14} :catch_d16
goto/16 :goto_10
:catch_d16
move-exception v0
new-instance v1, Ljava/lang/StringBuilder;
invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
const-string v2, "req OFFLINE MODE Screen move to system - occurs Exception : "
invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v1
invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;
move-result-object v0
invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->x(Ljava/lang/String;)V
goto/16 :goto_10
:sswitch_d33
const-string v0, "VIT_NAVI_CIRCUIT_LAPTIMER_BUTTON(778)"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v0
invoke-static {v0, p1}, Lcom/mnsoft/navi/message/c;->j(Landroid/content/Context;I)V
goto/16 :goto_10
:sswitch_d41
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v2, "VIT_CIRCUIT_STATUSBAR_BUTTON_STATE = "
invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
if-ne p1, v1, :cond_d75
invoke-static {}, Lcom/mnsoft/navi/NaviApp;->cm()Landroid/os/Handler;
move-result-object v0
if-eqz v0, :cond_d68
invoke-static {}, Lcom/mnsoft/navi/NaviApp;->cm()Landroid/os/Handler;
move-result-object v0
const/16 v1, 0x1c
invoke-virtual {v0, v1}, Landroid/os/Handler;->sendEmptyMessage(I)Z
:cond_d68
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v0
invoke-static {}, Lcom/mnsoft/navi/b/i;->fz()Z
move-result v1
invoke-static {v0, v1}, Lcom/mnsoft/navi/message/c;->d(Landroid/content/Context;Z)V
goto/16 :goto_10
:cond_d75
invoke-static {}, Lcom/mnsoft/navi/NaviApp;->cm()Landroid/os/Handler;
move-result-object v0
if-eqz v0, :cond_10
invoke-static {}, Lcom/mnsoft/navi/NaviApp;->cm()Landroid/os/Handler;
move-result-object v0
const/16 v1, 0x1b
invoke-virtual {v0, v1}, Landroid/os/Handler;->sendEmptyMessage(I)Z
goto/16 :goto_10
:sswitch_d86
const-string v0, "VIT_RES_CIRCUIT_MAP_EXIST(783)"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v0
invoke-static {v0, p1}, Lcom/mnsoft/navi/message/c;->k(Landroid/content/Context;I)V
goto/16 :goto_10
:sswitch_d94
new-instance v0, Ljava/lang/StringBuilder;
invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
const-string v2, "VIT_REQ_STATUSBAR_ALL_BUTTON_SHOW_HIDE = "
invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
if-ne p1, v1, :cond_dbd
invoke-static {}, Lcom/mnsoft/navi/NaviApp;->cm()Landroid/os/Handler;
move-result-object v0
if-eqz v0, :cond_10
invoke-static {}, Lcom/mnsoft/navi/NaviApp;->cm()Landroid/os/Handler;
move-result-object v0
const/16 v1, 0x24
invoke-virtual {v0, v1}, Landroid/os/Handler;->sendEmptyMessage(I)Z
goto/16 :goto_10
:cond_dbd
invoke-static {}, Lcom/mnsoft/navi/NaviApp;->cm()Landroid/os/Handler;
move-result-object v0
if-eqz v0, :cond_10
invoke-static {}, Lcom/mnsoft/navi/NaviApp;->cm()Landroid/os/Handler;
move-result-object v0
const/16 v1, 0x25
invoke-virtual {v0, v1}, Landroid/os/Handler;->sendEmptyMessage(I)Z
goto/16 :goto_10
:sswitch_dce
const-string v0, "VIT_CIRCUIT_BUTTON_IMAGE_CHANGED (784)"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v0
invoke-static {v0, p1}, Lcom/mnsoft/navi/message/c;->l(Landroid/content/Context;I)V
goto/16 :goto_10
:sswitch_ddc
const-string v0, "VIT_ICP_REQUEST_VERSION_NAME"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v0, Landroid/content/Intent;
const-string v1, "com.telematics.req.icp.ServiceVersion"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V
goto/16 :goto_10
:sswitch_df1
:try_start_df1
invoke-static {}, Lcom/mnsoft/navi/b/i;->fW()Z
move-result v0
if-nez v0, :cond_10
const-string v0, "VIT_NOTI_VR_DB_WRITE_DONE sent"
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
new-instance v0, Landroid/content/Intent;
const-string v1, "com.mnsoft.navi.noti.VR_DB_WRITE_DONE"
invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
invoke-static {}, Lcom/mnsoft/navi/NativeCall;->getCurrentContext()Landroid/content/Context;
move-result-object v1
invoke-virtual {v1, v0}, Landroid/content/Context;->sendStickyBroadcast(Landroid/content/Intent;)V
const/4 v0, 0x1
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->ba(Z)V
:try_end_e0e
.catch Ljava/lang/Exception; {:try_start_df1 .. :try_end_e0e} :catch_e10
goto/16 :goto_10
:catch_e10
move-exception v0
new-instance v1, Ljava/lang/StringBuilder;
invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
const-string v2, "VIT_NOTI_VR_DB_WRITE_DONE exception = "
invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
move-result-object v1
invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;
move-result-object v0
invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
move-result-object v0
invoke-static {v0}, Lcom/mnsoft/navi/b/i;->y(Ljava/lang/String;)V
goto/16 :goto_10
nop
:sswitch_data_e2a
.sparse-switch
0x14 -> :sswitch_11b
0x15 -> :sswitch_11b
0x16 -> :sswitch_11b
0x17 -> :sswitch_11b
0x18 -> :sswitch_1be
0x19 -> :sswitch_11b
0x1f -> :sswitch_267
0x24 -> :sswitch_288
0x27 -> :sswitch_27f
0x2a -> :sswitch_291
0x2b -> :sswitch_296
0x32 -> :sswitch_2a4
0x33 -> :sswitch_2d0
0x35 -> :sswitch_24d
0x39 -> :sswitch_270
0x42 -> :sswitch_18b
0x6f -> :sswitch_29b
0x73 -> :sswitch_10
0x78 -> :sswitch_3bf
0x79 -> :sswitch_3c9
0x7a -> :sswitch_3d3
0x7b -> :sswitch_3dd
0x7c -> :sswitch_3e4
0x7d -> :sswitch_3ee
0x7e -> :sswitch_409
0x82 -> :sswitch_43b
0x8e -> :sswitch_45a
0x12e -> :sswitch_11b
0x138 -> :sswitch_11b
0x13a -> :sswitch_4aa
0x13e -> :sswitch_11b
0x140 -> :sswitch_228
0x154 -> :sswitch_4c6
0x155 -> :sswitch_80e
0x156 -> :sswitch_7e3
0x157 -> :sswitch_5c3
0x159 -> :sswitch_667
0x15c -> :sswitch_85e
0x15d -> :sswitch_8ff
0x15e -> :sswitch_151
0x169 -> :sswitch_10
0x30a -> :sswitch_d33
0x30d -> :sswitch_d41
0x30f -> :sswitch_d86
0x310 -> :sswitch_dce
0x392 -> :sswitch_111
0x393 -> :sswitch_116
0x3e8 -> :sswitch_3b3
0x41d -> :sswitch_10
0x41e -> :sswitch_10
0x41f -> :sswitch_10
0x835 -> :sswitch_322
0x838 -> :sswitch_2f8
0x839 -> :sswitch_526
0x89d -> :sswitch_833
0x89e -> :sswitch_77a
0x89f -> :sswitch_7c7
0x8a5 -> :sswitch_921
0xfa0 -> :sswitch_463
0xfaa -> :sswitch_46c
0xfab -> :sswitch_48b
0x1388 -> :sswitch_716
0x138a -> :sswitch_739
0x138b -> :sswitch_74e
0x138e -> :sswitch_a03
0x138f -> :sswitch_a31
0x1397 -> :sswitch_d94
0x13ef -> :sswitch_9c9
0x1453 -> :sswitch_a88
0x1455 -> :sswitch_aed
0x1456 -> :sswitch_b02
0x1457 -> :sswitch_b3c
0x1458 -> :sswitch_b51
0x145a -> :sswitch_b5f
0x14b4 -> :sswitch_b8a
0x14b6 -> :sswitch_bc1
0x14b7 -> :sswitch_bfa
0x14bf -> :sswitch_c2c
0x14c0 -> :sswitch_c57
0x14c3 -> :sswitch_c97
0x14c5 -> :sswitch_ca5
0x14c7 -> :sswitch_cb3
0x14c8 -> :sswitch_c82
0x14dc -> :sswitch_589
0x14e6 -> :sswitch_cde
0x1d56 -> :sswitch_7a5
0x1e28 -> :sswitch_96e
0x1e29 -> :sswitch_96e
0x1f42 -> :sswitch_ac2
0x2711 -> :sswitch_d1
0x2712 -> :sswitch_10
0x1415dec -> :sswitch_ddc
0x14180b3 -> :sswitch_11b
0x1421cf3 -> :sswitch_880
0x1421cf4 -> :sswitch_8bb
0x15026bf -> :sswitch_df1
0x150ea01 -> :sswitch_20b
0x1519068 -> :sswitch_cf7
0x160a17a -> :sswitch_7e
0x16e60fd -> :sswitch_4e
0x16e60fe -> :sswitch_8dd
0x17eb0c3 -> :sswitch_11
.end sparse-switch
.end method
