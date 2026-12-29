# Extra CoCo 3 modules beyond the default 80-col floppy recipe (used by frobio/lemmings, CoCoSDC, etc.)

SDC_FLAGS = -DCOCOSDC=1 -DITTYP=128

$(MODDIR)/llcocosdc.dr: llcocosdc.asm | $(MODDIR)
	$(AS) $(AFLAGS) $< $(ASOUT)$@ $(SDC_FLAGS)

$(MODDIR)/sd0_cocosdc.dd: superdesc.asm | $(MODDIR)
	$(AS) $(AFLAGS) $< $(ASOUT)$@ $(SDC_FLAGS) -DITDRV=0

$(MODDIR)/sd1_cocosdc.dd: superdesc.asm | $(MODDIR)
	$(AS) $(AFLAGS) $< $(ASOUT)$@ $(SDC_FLAGS) -DITDRV=1

RECIPE_OUTPUTS += \
	$(MODDIR)/covdg.io \
	$(MODDIR)/term_vdg.dt \
	$(MODDIR)/term_win40.dt \
	$(MODDIR)/rbsuper.dr \
	$(MODDIR)/llcocosdc.dr \
	$(MODDIR)/sd0_cocosdc.dd \
	$(MODDIR)/sd1_cocosdc.dd
