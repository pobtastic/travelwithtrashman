; Copyright New Generation Software 1984, 2027 ArcadeGeek LTD.
; Label naming is loosely based on Action_ActionName_SubAction e.g. Print_HighScore_Loop.

> $4000 @rom
> $4000 @start
> $4000 @expand=#DEF1(#SKOOLKID(addr,anchor=0)(name)#HTML(<a rel="noopener nofollow" href="https://skoolkit.ca/disassemblies/rom/#IF({{mode[base]}}==16)(hex/)asm/#IF({{mode[base]}}==16)(#EVAL({addr},16,4),#EVAL({addr})).html#IF({anchor})(#CHR(35)#IF({{mode[base]}}==16)(#EVAL({anchor},16,4),#EVAL({anchor})))">){name}#HTML(</a>))
> $4000 @expand=#DEF(#POKE()(anchor,text) #LINK(Pokes#$anchor)($text))
> $4000 @expand=#DEF(#COLOUR(id)#LET(ink=$id&$07)#IF({ink}>=$00)(INK:#MAP({ink})(UNKNOWN,$00:BLACK,$01:BLUE,$02:RED,$03:MAGENTA,$04:GREEN,$05:CYAN,$06:YELLOW,$07:WHITE)), #LET(paper=$id>>$03&$07)#IF({paper}>=$00)(PAPER:#MAP({paper})(UNKNOWN,$00:BLACK,$01:BLUE,$02:RED,$03:MAGENTA,$04:GREEN,$05:CYAN,$06:YELLOW,$07:WHITE))#LET(bright=$id&$40)#IF({bright}>$00)( (BRIGHT))#LET(flash=$id&$80)#IF({flash}>$00)( (FLASH: ON)))
> $4000 @expand=#DEF(#INK(id)#LET(bright=$id&$40)#LET(flash=$id&$80)#LET(ink=$id&$07)#IF({ink}>=$00)(#MAP({ink})(UNKNOWN,$00:BLACK,$01:BLUE,$02:RED,$03:MAGENTA,$04:GREEN,$05:CYAN,$06:YELLOW,$07:WHITE))#IF({bright}>$00)( (BRIGHT))#IF({flash}>$00)( (FLASH: ON)))
> $4000 @expand=#DEF(#LOCATION(addr,scale=$02)#POKES($8C30,$addr&$FF);($8C31,($addr>>$08)&$FF);($EFF2,$28);($EFF3,$8C)#POKES($8C35,$50);($8C36,$02)#SIM(start=$8600,stop=$8665)#SIM(start=$9052,stop=$9088)#SCR$scale)
> $4000 @expand=#DEF(#MONEY #LET(amount=(#PEEK(#PC+$01)*$0100)+#PEEK(#PC))#FORMAT$00(£{amount:X}))
> $4000 @expand=#DEF(#STATE(id)#MAP($id)(UNKNOWN,$00:Not visited,$03:Completed))
> $4000 @set-handle-unsupported-macros=1
b $4000 Loading Screen
@ $4000 org=$4000
@ $4000 label=Loading
D $4000 The screen shown while the game loads, and the memory which follows it.
N $4000 #UDGTABLE
. { =h Travel With Trashman Loading Screen. }
. { #SCR$02(loading) }
. UDGTABLE#
  $4000,$1800,$20 Pixels.
  $5800,$0300,$20 Attributes.
  $5B00,$0100,$08 Copied into place by #R$5C92.
  $5C00,$92,$08

> $5C92 @org
c $5C92 Start Game
@ $5C92 label=Start_Game
D $5C92 The loader runs from the last page of memory, so what belongs there is
. loaded at #R$5B00 instead. This copies it into place, over the loader.
  $5C92,$0B Copy #N$0100 bytes from #R$5B00 to #R$FF00(#N$FF00).
  $5C9D,$03 Jump to #R$8003.

u $5CA0

u $5D00
  $5D00,$01B0

g $5EB0 Paris Characters
@ $5EB0 label=Paris_Characters
D $5EB0 The characters for the Paris sub-game, #N$38 bytes each. There is room
. for six, but #R$AB17 only uses the first five. The layout is described at
. #R$6000.
B $5EB0,$0150,$08

b $6000 World Map/ Shadow Buffer
@ $6000 label=ShadowBuffer
D $6000 Holds the unpacked world map between the sub-games. During a sub-game,
. the same memory holds one background cell for each character square, followed
. by the characters and the scenery sprites. A background cell is:
. #TABLE(default,centre,centre)
. { =h Byte | =h Meaning }
. { #N$01 | Flags }
. { #N$02 | Priority }
. { #N$03-#N$04 | Graphic address }
. { #N$05 | Attribute }
. { #N$06 | Always #N($00), as there is nothing below the background }
. TABLE#
. The cells of a sprite are #N$08 bytes long:
. #TABLE(default,centre,centre)
. { =h Byte | =h Meaning }
. { #N$01 | Flags }
. { #N$02 | Flags (bits 3-7) and priority (bits 0-2) }
. { #N$03-#N$04 | Graphic address }
. { #N$05 | Attribute }
. { #N$06-#N$07 | Address of the item below (high byte first) }
. { #N$08 | Unused }
. TABLE#
. The flags are:
. #TABLE(default,centre,centre)
. { =h Bit | =h Meaning }
. { #N$00 | Solid to Trashman }
. { #N$01 | Solid to the other characters }
. { #N$02 | Needs to be redrawn }
. { #N$04 | Rubbish }
. { #N$05 | Character }
. { #N$06 | Trashman }
. { #N$07 | Depends on the sub-game }
. TABLE#
. Trashman and the other characters all start with these #N$08 bytes, and their
. sprite cells follow:
. #TABLE(default,centre,centre)
. { =h Byte | =h Meaning }
. { #N$01 | State }
. { #N$02-#N$03 | Previous position }
. { #N$04 | Previous frame }
. { #N$05-#N$06 | Position (address in the cell pointer table) }
. { #N$07 | Frame: bits 3-4 are the direction and bit 5 is for taking a step }
. { #N$08 | Delay counter }
. TABLE#
N $6000 The rows above the playarea.
  $6000,$0240,$06
N $6240 The playarea.
@ $6240 label=Playarea_Cells
  $6240,$0D80,$06
N $6FC0 The rows below the playarea.
  $6FC0,$0240,$06
N $7200 Trashman. The state bits are:
. #TABLE(default,centre,centre)
. { =h Bit | =h Meaning }
. { #N$00 | Some rubbish has been collected }
. { #N$01 | The cash balance has changed }
. { #N$03 | Used by #R$9712 to skip the leading zeroes }
. { #N$04 | Bumped into a character }
. { #N$07 | The bull is close by (Madrid only) }
. TABLE#
@ $7200 label=Trashman_State
  $7200,$01
@ $7201 label=Trashman_PreviousPosition
W $7201,$02
@ $7203 label=Trashman_PreviousFrame
  $7203,$01
@ $7204 label=Trashman_Position
W $7204,$02
@ $7206 label=Trashman_Frame
  $7206,$01
@ $7207 label=Trashman_DelayCounter
  $7207,$01 Counts down the frames until Trashman moves.
@ $7208 label=Trashman_SpriteCells
  $7208,$30,$08
@ $7238 label=Trashman_UnsteadyCounter
  $7238,$01 Trashman is unsteady while this isn't zero.
N $7239 The use of everything from here onwards depends on the sub-game.
. #TABLE(default,centre,centre,centre)
. { =h Location | =h Address | =h Use }
. { Paris | #R$7239(#N$7239) | Pointer to the rubbish list entry being moved }
. { Munich | #R$7239(#N$7239) | Delay before the drinkers change }
. { Munich | #R$723A(#N$723A) | Set while a group is drinking }
. { Munich | #R$723C(#N$723C) | Pointer to the group which is drinking }
. { Hong Kong | #R$7239(#N$7239) | Pointer to the dragon row being moved }
. { Hong Kong | #R$723B(#N$723B) | Column for the dragon }
. { Alice Springs | #R$7239(#N$7239) | Pointer to the shearer being moved }
. { Alice Springs | #R$723B(#N$723B) | Pointer to the sheep being moved }
. { Kanyu | #R$7239(#N$7239) | Which pounding frame is shown }
. { Kanyu | #R$723A(#N$723A) | Delay before the pounding frame changes }
. { Kanyu | #R$723B(#N$723B) | Delay before someone lowers their arms }
. TABLE#
@ $7239 label=SubGame_Workspace
  $7239,$01
  $723A,$01
  $723B,$01
W $723C,$02
  $723E,$02
@ $7240 label=SubGame_Sprites
W $7240,$02
  $7242,$16
@ $7258 label=Bull_State
  $7258,$01 In Madrid, the bull.
  $7259,$57
@ $72B0 label=Bull_FeetPointer
W $72B0,$02 In Madrid, points to the sprite cell with the bull's feet.
@ $72B2 label=Bull_FeetGraphic
W $72B2,$02 In Madrid, the other graphic for the bull's feet.
  $72B4,$4B
@ $72FF label=Samoa_CoconutInView
  $72FF,$01 In Samoa, set once the falling coconut is clear of the leaves.
  $7300,$04FE
@ $77FE label=Jerusalem_CharactersAtWall
  $77FE,$01 In Jerusalem, the number of characters at the wall.
@ $77FF label=Jerusalem_CharactersWalking
  $77FF,$01 In Jerusalem, the number of characters who are walking about.

u $7800

g $7801 Flight Path Counters And Directions
@ $7801 label=FlightPath_Counters
D $7801 The line-drawing counters and the step to take along each axis. Used
. by the routine at #R$899C.
B $7801,$01 X counter.
B $7802,$01 Y counter.
@ $7803 label=FlightPath_Directions
B $7803,$01 X direction (#N$01 or #N$FF).
B $7804,$01 Y direction (#N$01 or #N$FF).

g $7805 Current Location Co-ordinates
@ $7805 label=CurrentLocation_Coordinates
D $7805 The map position of the player. Used by the routines at #R$8666 and
. #R$899C.
B $7805,$02

g $7807 Destination Location Co-ordinates
@ $7807 label=DestinationLocation_Coordinates
D $7807 The map position which the player is flying to. Used by the routines at
. #R$8749 and #R$896C.
B $7807,$02

g $7809 Flight Path Distances
@ $7809 label=FlightPath_X_Distance
D $7809 Used by the routine at #R$899C.
B $7809,$01 The distance between the locations along the X axis.
@ $780A label=FlightPath_Y_Distance
B $780A,$01 The distance between the locations along the Y axis.
B $780B,$06

g $7811 Temporary Screen Location
@ $7811 label=Temporary_ScreenLocation
D $7811 Used by the routines at #R$8666 and #R$8749.
B $7811,$01

g $7812 Ticker Character Counter
@ $7812 label=Ticker_CharacterCounter
D $7812 The number of characters left to scroll onto the screen. Used by the
. routine at #R$81D4.
B $7812,$01

g $7813 Pointer: Ticker Character
@ $7813 label=Pointer_TickerCharacter
D $7813 Used by the routine at #R$81D4.
W $7813,$02

g $7815 Ticker Speed Counter
@ $7815 label=Ticker_SpeedCounter
D $7815 Counts down the pixels until the next character is needed. Used by the
. routine at #R$81D4.
B $7815,$01

g $7816 Ticker Character Buffer
@ $7816 label=Buffer_TickerCharacter
D $7816 The character which is being scrolled onto the screen. Used by the
. routine at #R$81D4.
B $7816,$08

g $781E Ticker Length
@ $781E label=Ticker_Length
D $781E The number of characters in the ticker message, which is kept so that
. the message can be repeated. Used by the routines at #R$81D4 and #R$837F.
B $781E,$01

g $781F Ticker Buffer Start
@ $781F label=Buffer_Ticker_Start
D $781F The ticker pointer is increased before each character is read, so it
. starts here. Used by the routine at #R$837F.
B $781F,$01

g $7820 Ticker Buffer
@ $7820 label=Buffer_Ticker
D $7820 The ticker message. Used by the routines at #R$835F and #R$837F.
B $7820,$A0,$08

g $78C0 Playarea Cell Pointers
@ $78C0 label=Playarea_CellPointers
D $78C0 During a sub-game, #R$7800 onwards holds a table with the address of the
. topmost item (high byte first) for all #N$0300 character squares. This is
. where the entries for the playarea begin. Positions are kept as addresses in
. this table, so moving by one square adds #N$02 and moving by one row adds
. #N$40. Used by the routine at #R$9134.
B $78C0,$3E,$02
  $78FE,$0502,$02

g $7E00 Rubbish List
@ $7E00 label=RubbishList
D $7E00 Holds every piece of rubbish in the playarea during a sub-game. Each
. entry is #N$0A bytes long; its state (bit 0 is set when it's in use), its
. position and then its sprite cell. Used by the routines at #R$939D and
. #R$9762.
B $7E00,$0203,$0A

c $8003 Initialise Game
@ $8003 label=Initialise_Game
D $8003 The start of the game. This shows the world map and the menu, then runs
. the main loop.
  $8003,$03 Call #R$8146.
N $8006 #HTML(#AUDIO0(tune.wav)(#INCLUDE(Tune)))
  $8006,$05 Write #N$01 to *#R$EFFF.
N $800B Pressing "SPACE" while the map is on the screen comes back here, so the
. stack has to be reset.
@ $800B label=Restart_Game
  $800B,$04 Set the stack pointer from *#SKOOLKID$5C4B(VARS).
N $800F Show the menu, for choosing the controls.
@ $800F label=Show_Menu
  $800F,$03 Call #R$8A61.
  $8012,$06 Write *#R$8E84 to *#R$7805.
  $8018,$08 Write #N$00 to: #LIST { *#R$EFFA } { *#R$EFFB } LIST#
  $8020,$03 Call #R$83AA.
  $8023,$03 Call #R$84D5.
N $8026 Start a new game, using the same controls as before.
@ $8026 label=Start_NewGame
  $8026,$03 Call #R$849D.
  $8029,$03 Call #R$803A.
N $802C The main loop. Each time around is one turn for one player.
@ $802C label=Game_Loop
  $802C,$03 Call #R$8600.
  $802F,$03 Call #R$8666.
  $8032,$03 Call #R$8749.
  $8035,$03 Call #R$899C.
  $8038,$02 Jump to #R$802C.

c $803A Initialise Location States
@ $803A label=Initialise_LocationStates
D $803A Marks every location as not visited, ready for a new game.
N $803A Start with Madrid, as it's the first location in the table Trashman can
. travel to (London doesn't count, that's the first game!).
  $803A,$03 Set a pointer in #REGhl for the first location state: #R$8EAA.
  $803D,$03 Set #N($0011,$04,$04) in #REGde, which is the count of data before
. the location name starts. The location names vary in length but the data for
. them does not.
  $8040,$02 Set a counter in #REGb of the number of locations which have a
. playable level for Trashman (#N$0D - one less than the total which includes
. London).
N $8042 Bits 0 and 1 of the state are for 1UP and 2UP, so this clears it for
. both of them.
@ $8042 label=Initialise_LocationState
  $8042,$02 Mark this location as: "#STATE$00".
N $8044 Keep moving forward one byte until the termination bit is found,
. signifying the final character of the location name.
@ $8044 label=Find_EndCharacter_Loop
  $8044,$01 Move forward one byte.
  $8045,$04 Jump to #R$8044 if the terminator bit is not set.
  $8049,$01 Move #REGhl to point to the next location state.
  $804A,$02 Decrease the location counter by one and loop back to #R$8042 until
. all of the location states have been processed.
M $804C,$08 Reset all the bits in *#R$EFFB except for the 1UP/ 2UP choice.
  $804C,$03 #REGa=*#R$EFFB.
  $804F,$02,b$01 Keep only bit 5 (1UP/ 2UP choice).
  $8051,$03 Write #REGa to *#R$EFFB.
  $8054,$01 Return.

c $8055 Wait While Updating The Map
@ $8055 label=Wait_WhileUpdatingMap
D $8055 Runs the sound, the ticker and the flashing map point for a number of
. frames.
R $8055 B Number of frames to wait
  $8055,$01 Stash the frame counter on the stack.
  $8056,$03 Call #R$8079.
  $8059,$03 Call #R$81D4.
  $805C,$03 Call #R$813C.
N $805F Update the location points once every eight frames. The current location
. is toggled four frames later, which makes it flash.
  $805F,$03 Fetch the frame count from *#R$EFFC.
  $8062,$02,b$01 Keep only bits 0-2.
  $8064,$02 Jump to #R$8072 if this is the first frame of the eight.
  $8066,$04 Jump to #R$8075 if it isn't time to toggle the current location.
  $806A,$03 Fetch the current location's map co-ordinates from *#R$7805.
  $806D,$03 Call #R$8A07.
  $8070,$02 Jump to #R$8075.
N $8072 This is the first frame of the eight.
@ $8072 label=Wait_WhileUpdatingMap_AllPoints
  $8072,$03 Call #R$81B3.
N $8075 Move on to the next frame.
@ $8075 label=Wait_WhileUpdatingMap_Next
  $8075,$01 Restore the frame counter from the stack.
  $8076,$02 Decrease the frame counter by one and loop back to #R$8055 until it
. is zero.
  $8078,$01 Return.

c $8079 Handler: Sound
@ $8079 label=Handler_Sound
D $8079 Plays one frame of whichever sound is requested in *#R$EFFF, then
. returns when the next frame starts. This also sets the speed of the game.
  $8079,$03 Fetch the frame count from *#SKOOLKID$5C78(FRAMES).
  $807C,$03 Write the frame count to *#R$EFFC.
  $807F,$02 Set the speaker toggle bit in #REGe.
  $8081,$01 Keep a copy of the frame count in #REGc, to detect the next frame.
  $8082,$03 Fetch the sound requests from *#R$EFFF.
  $8085,$04 Jump to #R$80D5 if the tune is already playing.
  $8089,$04 Jump to #R$80CB if the tune should be started.
  $808D,$04 Jump to #R$8096 if the "rubbish dropped" noise isn't requested.
  $8091,$02 Use a random pitch between #N$00-#N$7F.
  $8093,$03 Jump to #R$811C.
N $8096 Check for the "rubbish collected" noise.
@ $8096 label=Sound_CheckCollected
  $8096,$04 Jump to #R$809F if it isn't requested.
  $809A,$02 Use a random pitch between #N$00-#N$3F.
  $809C,$03 Jump to #R$811C.
N $809F The upper four bits each request a plain tone, from the lowest pitch to
. the highest.
@ $809F label=Sound_CheckTones
  $809F,$04 Jump to #R$80A7 if tone #N$01 isn't requested.
  $80A3,$02 Set the pitch to #N$C8.
  $80A5,$02 Jump to #R$80C1.
N $80A7 Check for the second tone.
@ $80A7 label=Sound_CheckTone_Second
  $80A7,$04 Jump to #R$80AF if tone #N$02 isn't requested.
  $80AB,$02 Set the pitch to #N$78.
  $80AD,$02 Jump to #R$80C1.
N $80AF Check for the third tone.
@ $80AF label=Sound_CheckTone_Third
  $80AF,$04 Jump to #R$80B7 if tone #N$03 isn't requested.
  $80B3,$02 Set the pitch to #N$50.
  $80B5,$02 Jump to #R$80C1.
N $80B7 Check for the fourth tone.
@ $80B7 label=Sound_CheckTone_Fourth
  $80B7,$04 Jump to #R$80BF if tone #N$04 isn't requested.
  $80BB,$02 Set the pitch to #N$32.
  $80BD,$02 Jump to #R$80C1.
N $80BF There is nothing to play, so just wait for the next frame.
@ $80BF label=Sound_Silence
  $80BF,$01 Halt operation (suspend CPU until the next interrupt).
  $80C0,$01 Return.
N $80C1 Play a tone. It only lasts for this frame, so clear the request.
@ $80C1 label=Sound_PlayTone
  $80C1,$03 Write the pitch to *#R$EFFE.
  $80C4,$05 Write #N$00 to *#R$EFFF.
  $80C9,$02 Jump to #R$8102.
N $80CB The tune was requested, so start from the first note.
@ $80CB label=Sound_StartTune
  $80CB,$02 Set bit 1 of #REGa ("tune is playing").
  $80CD,$03 Write #REGa to *#R$EFFF.
  $80D0,$03 Point #REGhl at the first note of #R$8FEB.
  $80D3,$02 Jump to #R$80E2.
N $80D5 Carry on with the tune.
@ $80D5 label=Sound_ContinueTune
  $80D5,$03 Point #REGhl at the frame which the current note finishes on:
. #R$EFDD.
  $80D8,$03 Fetch the frame count from *#SKOOLKID$5C78(FRAMES).
  $80DB,$04 Jump to #R$8102 if the current note hasn't finished yet.
  $80DF,$03 Point #REGhl at the next note, using *#R$EFDE.
N $80E2 Fetch the next note, unless this is the end of the tune.
@ $80E2 label=Sound_ReadNote
  $80E2,$05 Jump to #R$80EE if this isn't the end of the tune.
  $80E7,$05 Write #N$00 to *#R$EFFF, as the tune has finished.
  $80EC,$02 Jump to #R$80BF.
N $80EE Set up the next note; the pitch is in #REGa and the duration follows it.
@ $80EE label=Sound_StartNote
  $80EE,$01 Increment the tune pointer by one.
  $80EF,$01 Fetch the note duration and store it in #REGb.
  $80F0,$01 Increment the tune pointer by one.
  $80F1,$03 Write the pointer to the next note to *#R$EFDE.
  $80F4,$03 Point #REGhl at the current pitch: #R$EFFE.
  $80F7,$01 Compare the pitch with the previous one.
  $80F8,$01 Write the new pitch to *#REGhl.
  $80F9,$02 Jump to #R$80FD if the pitch has changed.
N $80FB The same note twice would run together, so make its first frame silent.
  $80FB,$02 Clear the speaker toggle bit in #REGe.
N $80FD Work out when this note will finish.
@ $80FD label=Sound_SetNoteEnd
  $80FD,$02 Add the note duration to the current frame.
  $80FF,$03 Write #REGa to *#R$EFDD.
N $8102 Toggle the speaker at the requested pitch until the next frame.
@ $8102 label=Sound_Tone
  $8102,$03 Point #REGhl at the delay counter: #R$EFFD.
N $8105 The delay sets the pitch, as the speaker is only toggled when it runs
. out.
@ $8105 label=Sound_Tone_Loop
  $8105,$05 Return if *#SKOOLKID$5C78(FRAMES) has changed.
  $810A,$01 Decrease *#R$EFFD by one.
  $810B,$02 Jump to #R$8105 until the delay is zero.
  $810D,$04 Reset the delay from the pitch held by *#R$EFFE.
  $8111,$03 Fetch the border and speaker bits from *#R$99CC.
  $8114,$01 Flip the speaker bit using #REGe.
  $8115,$03 Write #REGa to *#R$99CC.
  $8118,$02 Send it to the speaker (and the border).
  $811A,$02 Jump to #R$8105.
N $811C Make a noise by using a random delay, until the next frame.
@ $811C label=Sound_Noise
  $811C,$02,b$01 Keep only bits 4-7, which clears the request for this noise.
  $811E,$03 Write #REGa to *#R$EFFF.
  $8121,$03 Point #REGhl at the delay counter: #R$EFFD.
N $8124 This works like the tone above, but the delay is random each time.
@ $8124 label=Sound_Noise_Loop
  $8124,$05 Return if *#SKOOLKID$5C78(FRAMES) has changed.
  $8129,$01 Decrease *#R$EFFD by one.
  $812A,$02 Jump to #R$8124 until the delay is zero.
  $812C,$03 Call #R$9619.
  $812F,$01 Limit the random number using the mask in #REGb.
  $8130,$01 Write the new delay to *#R$EFFD.
  $8131,$03 Fetch the border and speaker bits from *#R$99CC.
  $8134,$01 Flip the speaker bit using #REGe.
  $8135,$03 Write #REGa to *#R$99CC.
  $8138,$02 Send it to the speaker (and the border).
  $813A,$02 Jump to #R$8124.

c $813C Test Return To Menu
@ $813C label=Test_ReturnToMenu
D $813C Goes back to the menu if "SPACE" is pressed. This is checked once every
. frame while the map is on the screen.
  $813C,$04 Read from the keyboard;
. #TABLE(default,centre,centre,centre,centre,centre,centre)
. { =h,r2 Port Number | =h,c5 Bit }
. { =h 0 | =h 1 | =h 2 | =h 3 | =h 4 }
. { #N$7F | SPACE | SYMBOL SHIFT | M | N | B }
. TABLE#
  $8140,$03 Return if "SPACE" is not being pressed.
  $8143,$03 Jump to #R$800B.

c $8146 Print World Map
@ $8146 label=Print_WorldMap
D $8146 Unpacks the world map into the shadow buffer, then copies it to the
. screen and sets the attributes.
N $8146 #POKES$8C28,$50;$8C29,$4F;$8C2A,$42;$8C2B,$53;$8C2C,$54
. #POKES$8C2D,$45;$8C2E,$52;$EFF2,$28;$EFF3,$8C
. #UDGTABLE { #SIM(start=$8146,stop=$81AB)#SCR$02(world-map) } UDGTABLE#
  $8146,$04 Point #REGix at the world map data: #R$F000.
  $814A,$03 Point #REGhl at the shadow buffer: #R$6000.
  $814D,$02 Start with #REGe as #N($FF), so that the first run is clear pixels.
  $814F,$02 Set a marker in #REGd, to count the eight pixels of each output
. byte.
  $8151,$02 Set #REGa to #N($00), to test for the end of a run.
N $8153 Each byte of the map is the length of a run of pixels. The runs
. alternate between clear and set pixels.
@ $8153 label=WorldMap_Loop
  $8153,$02 Increment the map data pointer by one.
  $8155,$03 Load the length of the next run into #REGb.
  $8158,$01 Switch #REGe from #N$FF to #N($00), for a run of clear pixels.
  $8159,$02 Jump to #R$815D if this is a run of clear pixels.
  $815B,$02 Set #REGe to #N$FF instead, for a run of set pixels.
N $815D Write the run one pixel at a time.
@ $815D label=WorldMap_ExpandData
  $815D,$02 Copy the pixel into the carry flag.
  $815F,$02 Rotate the pixel into the output byte at *#REGhl.
  $8161,$01 Decrease the number of pixels left in this run by one.
  $8162,$02 Move the marker right by one pixel.
  $8164,$02 Jump to #R$816B if all eight pixels of the output byte are filled.
  $8166,$03 Jump to #R$815D if there are any pixels left in this run.
N $8169 This run is finished, so move on to the next one.
  $8169,$02 Jump to #R$8153.
N $816B Move to the next byte of the shadow buffer.
@ $816B label=WorldMap_NextByte
  $816B,$01 Increment the shadow buffer pointer by one.
  $816C,$02 Set #REGa to #N$78 (the high byte of the shadow buffer end address).
  $816E,$03 Jump to #R$8186 if the end of the shadow buffer has been reached.
  $8171,$01 Fetch the number of pixels left in this run.
  $8172,$04 Jump to #R$8180 if there are at least #N$08 pixels left.
  $8176,$02 Check if this run is finished.
  $8178,$02 Reset the marker in #REGd for the next output byte.
  $817A,$02 Jump to #R$8153 if this run is finished.
  $817C,$02 Set #REGa back to #N($00), to test for the end of a run.
  $817E,$02 Jump to #R$815D.
N $8180 There are enough pixels left to fill a whole byte at once.
@ $8180 label=WorldMap_FullByte
  $8180,$01 Write eight pixels to the shadow buffer.
  $8181,$03 Subtract these #N$08 pixels from the number left in this run.
  $8184,$02 Jump to #R$816B.
N $8186 Due to the way the decompression works, the image is left with a
. trailing line - this is what it would look like if we didn't clear the right
. edge of the map.
. #PUSHS
. #UDGTABLE
. { #SIM(start=$8146,stop=$8186)#SIM(start=$8193,stop=$81AB)#SCR$02(world-map-no-clear) }
. UDGTABLE#
. #POPS
N $8186 Clear the right edge of the map.
@ $8186 label=WorldMap_ClearEdge
  $8186,$03 Point #REGhl at the right edge of the first row: #R$6000(#N$601F).
  $8189,$03 Set the row width in #REGde (#N($0020,$04,$04) bytes is one whole
. row).
  $818C,$02 Set a counter in #REGb of the number of rows to process (#N$C0).
N $818E Only the last pixel of each row needs to be cleared.
@ $818E label=WorldMap_ClearEdge_Loop
  $818E,$02 Reset bit 0 of *#REGhl.
  $8190,$01 Move to the next row.
  $8191,$02 Decrease the row counter by one and loop back to #R$818E until all
. rows have been processed.
N $8193 The map is finished, so show it.
  $8193,$0B Copy #N$1800 bytes from #R$6000 to #N$4000 (screen buffer).
N $819E Colour the whole of the attribute buffer #COLOUR$4E.
  $819E,$03 Copy from the start of the attribute buffer: #N$5800 (attribute
. buffer).
  $81A1,$03 Copy to the byte after it: #N$5801 (attribute buffer).
  $81A4,$03 Set the number of bytes to copy: #N$02FF.
  $81A7,$02 Write #COLOUR$4E to *#REGhl.
  $81A9,$02 Copy #N$02FF more bytes to the rest of the attribute buffer.
  $81AB,$05 Write #N$01 to *#R$99CC.
  $81B0,$02 Set the border to #INK$01.
  $81B2,$01 Return.

c $81B3 Flash Location Map Points
@ $81B3 label=Flash_LocationMapPoints
D $81B3 Toggles the point on the map for every location, which makes them all
. flash.
N $81B3 Starting with the first location, London.
  $81B3,$04 Point #REGix at the first location: #R$8E82.
  $81B7,$02 Set a counter in #REGb for the total number of locations (#N$0E).
N $81B9 Toggle the point for this location, then find the next one.
@ $81B9 label=Flash_LocationMapPoints_Loop
  $81B9,$01 Stash the locations count on the stack.
  $81BA,$06 Load the map co-ordinates for the current location into #REGhl.
  $81C0,$03 Call #R$8A07.
  $81C3,$05 Add #N($0016,$04,$04) to #REGix which is a safe place to land to
. find the next location.
N $81C8 All locations end with the string for the location name, so now move
. through the string to find the terminating bit. This is necessary as the
. location names have varying lengths.
@ $81C8 label=Check_Terminator_Loop
  $81C8,$04 Is this the last character of the location name?
  $81CC,$02 Move to the next character of the location name.
  $81CE,$02 Keep jumping back to #R$81C8 until the terminating bit 7 is found.
  $81D0,$01 Restore the locations count from the stack.
  $81D1,$02 Decrease the locations count by one and loop back to #R$81B9 until
. locations have been processed.
  $81D3,$01 Return.

c $81D4 Handler: Ticker
@ $81D4 label=Handler_Ticker
D $81D4 Scrolls the ticker message to the left by one pixel, and fetches the
. next character or message when it's needed.
N $81D4 Example messaging (note, this is two frames at a time - the game is
. smoother - plus, in the game the message starts off-screen). #PUSHS
. #POKES($EFFA,$80);$8C30,$82;$8C31,$8E;$EFF8,$01#SIM(start=$823B,stop=$839E)
. #FOR$01,$50||x|#SIM(start=$8059,stop=$805C)||
. #UDGTABLE {
. #FOR$01,$FF||x|#SIM(start=$8059,stop=$805C)#SIM(start=$8059,stop=$805C)
. #SCR$02,$00,$16,$20,$01(*ticker-x)#PLOT(0,0,0)(ticker-x)
. ||
. #FRAMES#((ticker-1,$08;#FOR$02,$FF||x|ticker-x|;||))(ticker-animation)
. } UDGTABLE# #POPS
  $81D4,$06 Return if the ticker is not currently enabled.
N $81DA Is the current character still being scrolled onto the screen?
  $81DA,$03 Point #REGhl at the count of pixels left to scroll: #R$7815.
  $81DD,$03 Decrease *#R$7815 by one and jump to #R$8220 if it is not zero.
  $81E0,$02 Reset *#R$7815 to #N$07.
N $81E2 Is there any more of the message left?
  $81E2,$03 Point #REGhl at the count of characters left: #R$7812.
  $81E5,$03 Decrease *#R$7812 by one and jump to #R$8207 if it is not zero.
  $81E8,$07 Jump to #R$81FE if bit 1 ("Flight Path In-Progress") of *#R$EFFB is
. set.
  $81EF,$07 Jump to #R$81FB if there are no more messages to show (*#R$EFFA is
. zero).
  $81F6,$03 Call #R$823B.
  $81F9,$02 Jump to #R$81D4.
N $81FB The ticker animation is complete, so reset the state flag.
@ $81FB label=TickerAnimation_Complete
  $81FB,$02 Set the ticker bit in *#R$EFFB to "ticker OFF".
  $81FD,$01 Return.
N $81FE Flying, so repeat the same message until the flight is over.
@ $81FE label=Handler_Ticker_Repeat
  $81FE,$03 Fetch the length of the message from *#R$781E.
  $8201,$03 Call #R$8388.
  $8204,$03 Jump to #R$81D4.
N $8207 Fetch the next character of the message.
@ $8207 label=Handler_Ticker_NextCharacter
  $8207,$03 Fetch the pointer to the next character from *#R$7813.
  $820A,$04 Increment *#R$7813 by one.
  $820E,$06 Fetch the character code and multiply it by #N$08.
  $8214,$04 Add this to #R$F840(#N$F740), to point at the character in the font.
  $8218,$08 Copy #N($0008,$04,$04) bytes from *#REGhl to #R$7816.
N $8220 Rotate the messaging left across the screen.
@ $8220 label=Rotate_Ticker
  $8220,$02 Set a counter in #REGc for the lines (bytes) in a character (#N$08).
  $8222,$03 Point #REGhl at the character which is being scrolled: #R$7816.
  $8225,$03 Point #REGde at the right-hand end of the ticker, #N$50DF (screen
. buffer).
N $8228 Each line of the ticker takes its new pixel from the same line of the
. waiting character.
@ $8228 label=Rotate_Ticker_Loop
  $8228,$02 Rotate the next pixel of the character into the carry flag.
  $822A,$01 Stash the ticker address on the stack.
  $822B,$01 Move the ticker address to #REGhl, and the character pointer to
. #REGde.
N $822C Rotate the current line.
  $822C,$02 Set a counter in #REGb for the number of characters in a line
. (#N$20).
N $822E Each character passes its leftmost pixel on to the one before it.
@ $822E label=Rotate_TickerLine_Loop
  $822E,$02 Rotate the pixels left by one, bringing in the pixel from the right.
  $8230,$01 Move one character to the left.
  $8231,$02 Decrease the character counter by one and loop back to #R$822E until
. it is zero.
  $8233,$01 Restore the ticker address from the stack.
  $8234,$01 Move down one pixel line.
  $8235,$01 Move the character pointer back to #REGhl, and the ticker address to
. #REGde.
  $8236,$01 Move to the next line of the character.
  $8237,$03 Decrease the line counter by one and jump back to #R$8228 until it
. is zero.
  $823A,$01 Return.

c $823B Generate Ticker Messaging
@ $823B label=Messaging_GenerateTicker
D $823B Builds the next ticker message, using the bits in *#R$EFFA to decide
. what has happened to the player.
N $823B These examples are generated with the location being "London" so
. obviously aren't possible to see in the actual game (given London isn't a
. playable level - that's the first game!).
N $823B Note, this isn't a complete list - as some vary with the bonus points
. messaging:
. #PUSHS #POKES$8C30,$82;$8C31,$8E;$EFF8,$01
. #UDGTABLE(default,centre,centre)
. { =h Bit | =h Message }
. #FOR$01,$07//x/{ #Nx | #POKES($EFFA,$01<<x)#SIM(start=$823B,stop=$839E)#FONT#($F840,attr=$4E,chars=$00(#STR($7820,$01,$A0)))(ticker-#Nx) }//
. UDGTABLE# #POPS
  $823B,$03 Call #R$835F.
N $823E Check the game state bits in turn, until one of them needs a message.
  $823E,$07 Jump to #R$826F if the player hasn't been "deported from Russia".
N $8245 Player has been deported from Russia, so handle displaying the
. messaging in the ticker.
  $8245,$02 Reset bit 2 ("Deported From Russia") in *#R$EFFA.
  $8247,$02 Reset bit 0 ("Location Cleaned Up") of *#R$EFFA.
  $8249,$06 Add ... "#STR($8CF0)" to the ticker buffer.
  $824F,$02 Set the spacing to #N$5A in #REGa.
  $8251,$08 Jump to #R$837F if the player has no bonus points.
  $8259,$02 Reset bit 1 ("Has Bonus Points?") of *#R$EFFA.
  $825B,$06 Add ... "#STR($8D17)" to the ticker buffer.
  $8261,$03 Add the player's bonus points to the ticker buffer.
  $8264,$06 Add ... "#STR($8DB1)" to the ticker buffer.
  $826A,$05 Set the spacing to #N$78 and jump to #R$837F.
N $826F Test if the player has been hit by the bull in Madrid.
@ $826F label=Ticker_CheckKilledInSpain
  $826F,$04 Jump to #R$829D if the player has not been hit by the bull.
N $8273 Player has been hit by the bull, so handle displaying the
. messaging in the ticker.
  $8273,$02 Reset bit 3 ("Hit By The Bull") of *#R$EFFA.
  $8275,$02 Reset bit 0 ("Location Cleaned Up") of *#R$EFFA.
  $8277,$06 Add ... "#STR($8D30)" to the ticker buffer.
  $827D,$02 Set the spacing to #N$55 in #REGa.
  $827F,$08 Jump to #R$837F if the player has no bonus points.
  $8287,$02 Reset bit 1 ("Has Bonus Points?") of *#R$EFFA.
  $8289,$06 Add ... "#STR($8D55)" to the ticker buffer.
  $828F,$03 Add the player's bonus points to the ticker buffer.
  $8292,$06 Add ... "#STR($8D5A)" to the ticker buffer.
  $8298,$05 Set the spacing to #N$8E and jump to #R$837F.
N $829D Did the player manage to complete the sub-game?
@ $829D label=Ticker_CheckSubGameWasSuccess
  $829D,$04 Jump to #R$82B7 if the player hasn't cleaned up the location.
  $82A1,$02 Reset bit 0 ("Location Cleaned Up") of *#R$EFFA.
  $82A3,$06 Add ... "#STR($8D8B)" to the ticker buffer.
  $82A9,$03 Add the current location name to the ticker buffer.
  $82AC,$06 Add ... "#STR($8DA3)" to the ticker buffer.
  $82B2,$05 Set the spacing to #N$5A and jump to #R$837F.
N $82B7 As above, but also with bonus points.
@ $82B7 label=Ticker_CheckSubGameWasSuccess_WithBonusPoints
  $82B7,$04 Jump to #R$82DA if the player has no bonus points.
N $82BB Player has completed the sub-game and has bonus points, so handle
. displaying the messaging in the ticker.
  $82BB,$02 Reset bit 1 ("Has Bonus Points?") of *#R$EFFA.
  $82BD,$06 Add ... "#STR($8D8B)" to the ticker buffer.
  $82C3,$03 Add the current location name to the ticker buffer.
  $82C6,$06 Add ... "#STR($8DA5)" to the ticker buffer.
  $82CC,$03 Add the player's bonus points to the ticker buffer.
  $82CF,$06 Add ... "#STR($8DB1)" to the ticker buffer.
  $82D5,$05 Set the spacing to #N$6E and jump to #R$837F.
N $82DA Is the player out of money and stranded in their current location?
@ $82DA label=Ticker_CheckStranded
  $82DA,$04 Jump to #R$82F4 if the player is not "stranded" (doesn't have enough
. money to fly).
N $82DE Player is stranded in their current location, so handle displaying the
. messaging in the ticker.
  $82DE,$02 Reset bit 4 ("Stranded") of *#R$EFFA.
  $82E0,$06 Add ... "#STR($8CC3)" to the ticker buffer.
  $82E6,$03 Add the current location name to the ticker buffer.
  $82E9,$06 Add ... "#STR($8CD0)" to the ticker buffer.
  $82EF,$05 Set the spacing to #N$50 and jump to #R$837F.
N $82F4 Check for having no way to leave.
@ $82F4 label=Ticker_CheckAffordToFly
  $82F4,$04 Jump to #R$830E if the player can afford to fly to someplace else.
N $82F8 The player is broke and can't afford to fly to a new destination, so
. handle displaying this in the ticker.
  $82F8,$02 Reset bit 5 ("Can't Afford To Fly") of *#R$EFFA.
  $82FA,$06 Add ... "#STR($8CC3)" to the ticker buffer.
  $8300,$03 Add the current location name to the ticker buffer.
  $8303,$06 Add ... "#STR($8CDC)" to the ticker buffer.
  $8309,$05 Set the spacing to #N$5A and jump to #R$837F.
N $830E Check for having finished the game.
@ $830E label=Ticker_CheckGameWasCompleted
  $830E,$04 Jump to #R$8322 if the player hasn't yet completed all the
. sub-games.
N $8312 Player has completed all the sub-games, so handle displaying the
. messaging in the ticker.
  $8312,$02 Reset bit 6 ("Completed All Locations") of *#R$EFFA.
  $8314,$06 Add ... "#STR($8DBC)" to the ticker buffer.
  $831A,$03 Add the current location name to the ticker buffer.
  $831D,$05 Set the spacing to #N$78 and jump to #R$837F.
N $8322 The only thing left to check for is a flight.
@ $8322 label=Ticker_CheckFlyingToNewDestination
  $8322,$03 Just return if the player is not flying somewhere new, there are no
. more conditions covered.
N $8325 Player is flying to a new destination, so handle displaying the
. messaging in the ticker.
  $8325,$02 Reset bit 7 ("Flying To New Destination") of *#R$EFFA.
  $8327,$06 Add ... "#STR($8CBA)" to the ticker buffer.
  $832D,$03 Add the current location name to the ticker buffer.
  $8330,$05 Set the spacing to #N$46 and jump to #R$837F.
N $8335 Add the player's bonus points count to the ticker.
@ $8335 label=Add_BonusPointsToTicker
  $8335,$03 Start with the high byte of the profit, at #R$EFF8.
  $8338,$04 Point #REGix at the game state: #R$EFFB.
  $833C,$04 Set bit 4 ("Used for printing scores/ stripping off leading
. zeroes") of *#REGix+#N$00.
  $8340,$02 Set a counter in #REGc for the number of bytes (#N$02).
N $8342 Each byte holds two digits, with the higher one first.
@ $8342 label=Process_BonusPointsDigit_Loop
  $8342,$02 Set a counter in #REGb for the number of digits in each byte
. (#N$02).
N $8344 Turn the digit into its ASCII character.
@ $8344 label=Process_BonusPoints_Loop
  $8344,$02 Load #REGa with ASCII "0" (#N$30).
  $8346,$02 Extract the next digit into the accumulator.
N $8348 Don't print any zeroes while bit 4 is set, it's only unset when a
. printable digit is "found" (i.e. not a zero). Once it is, then the zero
. characters are set freely (e.g. we won't print 001, but we will print 100).
  $8348,$06 Jump to #R$8356 if bit 4 of *#REGix+#N$00 is not set.
N $834E Strip off leading zeroes.
  $834E,$04 Jump to #R$8358 if the current digit is "0".
N $8352 The digit is not a zero, so flag and process.
  $8352,$04 Reset bit 4 ("Used for printing scores/ stripping off leading
. zeroes") of *#REGix+#N$00.
N $8356 Any zeroes after the first digit are printed too.
@ $8356 label=Write_DigitToTickerBuffer
  $8356,$01 Write the digit to the ticker buffer.
  $8357,$01 Increment the ticker buffer pointer by one.
N $8358 Leading zeroes come straight here, so they aren't added to the message.
@ $8358 label=Process_BonusPoints_NextNumber
  $8358,$02 Decrease the digit counter by one and loop back to #R$8344 until it
. is zero.
N $835A The low byte is stored first, so work backwards from the high byte.
  $835A,$01 Move back to the previous byte of the profit.
  $835B,$01 Decrease the byte counter by one.
  $835C,$02 Jump to #R$8342 until both bytes of the profit have been processed.
  $835E,$01 Return.

c $835F Initialise Ticker Buffer
@ $835F label=Initialise_TickerBuffer
D $835F Starts every ticker message with "#STR($8C99)" and the player's name.
N $835F Add "#STR($8C99)" into the ticker buffer.
  $835F,$03 Point #REGhl at the message: #R$8C99.
  $8362,$03 Point #REGde at the start of the ticker buffer: #R$7820.
  $8365,$03 Call #R$839F.
N $8368 Add the active player's name into the ticker buffer.
  $8368,$03 Point #REGhl at the active player's name, using *#R$EFF2.
  $836B,$03 Jump to #R$839F.

c $836E Add Location To Ticker Buffer
@ $836E label=Add_LocationToTickerBuffer
D $836E Adds the name of the active player's current location to the ticker
. message.
  $836E,$04 Point #REGix at the active player's data, using *#R$EFF2.
  $8372,$06 Load the current location pointer to #REGhl.
N $8378 Add #N($0011,$04,$04) to #REGhl, which is the count of data before the
. location name string starts.
.
. The location names vary in length but the data for them does not.
  $8378,$04 Point #REGhl at the location name.
  $837C,$03 Jump to #R$839F.

c $837F Add Spacing To Fill Ticker Buffer
@ $837F label=Add_SpacingToFillTickerBuffer
D $837F Fills the rest of the ticker message with spaces so that it scrolls off
. the screen, then turns the ticker on.
R $837F A Final position for spacing
R $837F DE Starting address in #R$7820
  $837F,$01 Exchange the #REGde and #REGhl registers.
N $8380 Add one space at a time.
@ $8380 label=Add_SpacingToFillTickerBuffer_Loop
  $8380,$03 Jump to #R$8388 if the spaces have reached the final position.
  $8383,$02 Write an ASCII space (#N$20) to *#REGhl.
  $8385,$01 Move to the next position in the ticker buffer.
  $8386,$02 Jump to #R$8380.
N $8388 This entry point is for repeating a message which is already in the
. buffer.
@ $8388 label=Add_SpacingToFillTickerBuffer_Done
  $8388,$05 Write #N$01 to *#R$7815.
  $838D,$06 Write the final spacing position to: #LIST { *#R$7812 } { *#R$781E }
. LIST#
  $8393,$06 Write #R$781F to *#R$7813.
  $8399,$05 Set bit 0 ("Ticker On/ Off") of *#R$EFFB to turn the ticker on.
  $839E,$01 Return.

c $839F Add String To Buffer
@ $839F label=Add_StringToBuffer
D $839F Copies a string which ends with bit 7 set, leaving that bit out of the
. copy.
R $839F DE Buffer address
R $839F HL Message string
  $839F,$01 Fetch a character from the string and store it in #REGa.
  $83A0,$02,b$01 Strip off the termination bit.
  $83A2,$01 Write the character to the buffer.
  $83A3,$02 Test if bit 7 of the current character is set.
  $83A5,$01 Increment the message string pointer by one.
  $83A6,$01 Increment the buffer pointer by one.
  $83A7,$02 Jump to #R$839F until the termination bit is set.
  $83A9,$01 Return.

c $83AA Show Game Menu
@ $83AA label=Show_GameMenu
D $83AA Shows the menu, and sets up the chosen controls in #R$EFE0.
N $83AA #PUSHS #UDGTABLE
. { #SIM(start=$83AA,stop=$83DF)#SCR$02(main-menu) }
. UDGTABLE# #POPS
N $83AA Prints "#STR($8B31)".
  $83AA,$03 Point #REGhl at the message: #R$8B31.
  $83AD,$03 Point #REGde at where to print it: #N$504B (screen buffer).
  $83B0,$03 Call #R$8A3D.
  $83B3,$03 Point #REGhl at where to draw the underline: #N$506B (screen
. buffer).
  $83B6,$05 #R$8A37 the header with #N$0F character blocks of #N$FF.
N $83BB Prints "#STR($8B40)".
  $83BB,$03 Point #REGhl at the message: #R$8B40.
  $83BE,$03 Point #REGde at where to print it: #N$5089 (screen buffer).
  $83C1,$03 Call #R$8A3D.
N $83C4 Prints "#STR($8B53)".
  $83C4,$03 Point #REGhl at the message: #R$8B53.
  $83C7,$03 Point #REGde at where to print it: #N$50A9 (screen buffer).
  $83CA,$03 Call #R$8A3D.
N $83CD Prints "#STR($8B66)".
  $83CD,$03 Point #REGhl at the message: #R$8B66.
  $83D0,$03 Point #REGde at where to print it: #N$50C9 (screen buffer).
  $83D3,$03 Call #R$8A3D.
N $83D6 Prints "#STR($8B73)".
  $83D6,$03 Point #REGhl at the message: #R$8B73.
  $83D9,$03 Point #REGde at where to print it: #N$50E9 (screen buffer).
  $83DC,$03 Call #R$8A3D.
N $83DF Handle retrieving the player's input.
@ $83DF label=Show_GameMenu_InputLoop
  $83DF,$05 Read from the keyboard;
. #TABLE(default,centre,centre,centre,centre,centre,centre)
. { =h,r2 Port Number | =h,c5 Bit }
. { =h 0 | =h 1 | =h 2 | =h 3 | =h 4 }
. { #N$F7 | 1 | 2 | 3 | 4 | 5 }
. TABLE#
  $83E4,$02,b$01 Set bits 5-7 (to fill in the extra bits).
  $83E6,$04 Jump to #R$83F1 if any of the keys have been pressed.
  $83EA,$05 Call #R$8055 with a count of #N$05.
  $83EF,$02 Jump to #R$83DF.
N $83F1 Process the player's input.
@ $83F1 label=Show_GameMenu_HandleInput
  $83F1,$04 Jump to #R$841C if "1" was pressed.
N $83F5 Was Kempston joystick selected?
  $83F5,$03 Point #REGhl at the Kempston joystick controls: #R$8E55.
  $83F8,$04 Jump to #R$8418 if "2" was pressed.
N $83FC Was Interface 2 joystick selected?
  $83FC,$03 Point #REGhl at the Interface 2 joystick controls: #R$8E64.
  $83FF,$04 Jump to #R$840A if "3" was pressed.
N $8403 Was the Cursor joystick selected?
  $8403,$03 Point #REGhl at the cursor joystick controls: #R$8E73.
  $8406,$04 Jump back to #R$83DF if anything other than "4" was pressed.
N $840A Self-modifying code; see #R$85F4.
@ $840A label=Set_NoOperation
  $840A,$02 Use #N$00 (NOP) as the instruction to write to *#R$85F4.
N $840C Use this instruction, and copy the keys for this type of control.
@ $840C label=Set_ActiveKeyMap
  $840C,$03 Write #REGa to *#R$85F4.
  $840F,$08 Copy #N($000F,$04,$04) bytes from *#REGhl to *#R$EFE0.
  $8417,$01 Return.
N $8418 Self-modifying code; see #R$85F4.
N $8418 Invert the bits in the controls routine.
@ $8418 label=Set_KempstonJoystick
  $8418,$02 Use #N$2F (CPL) as the instruction to write to *#R$85F4.
  $841A,$02 Jump to #R$840C.
N $841C Self-modifying code; see #R$85F4.
@ $841C label=Set_UserDefinedKeys
  $841C,$05 Write #N$00 (NOP) to *#R$85F4.
  $8421,$03 Call #R$8A71.
N $8424 Prints "#STR($8B88)".
  $8424,$03 Point #REGhl at the message: #R$8B88.
  $8427,$03 Point #REGde at where to print it: #N$50A7 (screen buffer).
  $842A,$03 Call #R$8A3D.
N $842D Cycle through each key/ key messaging to collect the player's input.
N $842D Using #FOREACH($8B96,$8B9F,$8BA8,$8BB1,$8BBA)||n|"#STR(n,$01)"|, | and
. || strings.
  $842D,$03 Point #REGhl at the first message: #R$8B96.
  $8430,$02 Store a counter in #REGb of #N$05 for how many strings to print.
  $8432,$04 Point #REGix at the active controls: #R$EFE0.
N $8436 Ask for the key for each control in turn.
@ $8436 label=Set_Keys_Loop
  $8436,$03 Stash the string counter and active keymap position on the stack.
  $8439,$03 Point #REGde at where to print it: #N$50B5 (screen buffer).
  $843C,$03 Call #R$8A3D.
  $843F,$01 Stash the messaging pointer on the stack.
N $8440 Wait for a single key to be pressed.
@ $8440 label=Set_Keys_WaitForRelease
  $8440,$03 Call #R$8479.
N $8443 Keep the map and the sound going between each check of the keyboard.
@ $8443 label=Set_Keys_WaitForKey
  $8443,$05 Call #R$8055 with a count of #N$05.
  $8448,$03 Start with the first keyboard half-row.
N $844B Check each of the eight half-rows of the keyboard.
@ $844B label=Set_Keys_ReadKeyboard_Loop
  $844B,$02 Read from the keyboard;
. #TABLE(default,centre,centre,centre,centre,centre,centre)
. { =h,r2 Port Number | =h,c5 Bit }
. { =h 0 | =h 1 | =h 2 | =h 3 | =h 4 }
. { #N$FE | SHIFT | Z | X | C | V }
. { #N$FD | A | S | D | F | G }
. { #N$FB | Q | W | E | R | T }
. { #N$F7 | 1 | 2 | 3 | 4 | 5 }
. { #N$EF | 0 | 9 | 8 | 7 | 6 }
. { #N$DF | P | O | I | U | Y }
. { #N$BF | ENTER | L | K | J | H }
. { #N$7F | SPACE | SYMBOL SHIFT | M | N | B }
. TABLE#
  $844D,$02,b$01 Set bits 5-7 (to fill in the extra bits).
  $844F,$04 Jump to #R$8459 if any of the keys have been pressed.
  $8453,$02 Rotate #REGb left (with carry).
  $8455,$02 Jump back to #R$844B until all eight keyboard half-rows have been
. read.
  $8457,$02 Jump to #R$8443.
N $8459 A key was pressed, so work out which one.
@ $8459 label=Set_Keys_KeyPressed
  $8459,$01 Invert the bits in #REGa.
  $845A,$02,b$01 Keep only bits 0-4.
  $845C,$01 Store the bits of the pressed keys in #REGe.
N $845D Find which bit is set, as this is the key which was pressed.
@ $845D label=Set_Keys_FindKey_Loop
  $845D,$01 Rotate the next key into the carry flag.
  $845E,$02 Jump to #R$845D if the bit rotated out of #REGa was not set.
  $8460,$04 Jump to #R$8440 if another key in this half-row is being pressed
. too.
  $8464,$03 Restore the messaging pointer and active keymap position from the
. stack.
  $8467,$09 Write the keymap data to the current active key.
  $8470,$05 Add #N($0003,$04,$04) to #REGix to move to the next key.
  $8475,$01 Restore the string counter from the stack.
  $8476,$02 Decrease the string counter by one and loop back to #R$8436 until
. all keys have been collected.
  $8478,$01 Return.

c $8479 Wait For Key Release
@ $8479 label=Wait_ForKeyRelease
D $8479 Waits until no keys are being pressed. This is checked twice in a row,
. in case a key bounces.
  $8479,$05 Call #R$8055 with a count of #N$01.
  $847E,$03 Call #R$848E.
  $8481,$02 Jump to #R$8479 if a key is still being pressed.
N $8483 Repeat of the above.
  $8483,$05 Call #R$8055 with a count of #N$01.
  $8488,$03 Call #R$848E.
  $848B,$02 Jump to #R$8479 if a key is still being pressed.
  $848D,$01 Return.
N $848E Check if any key on the whole keyboard is being held down.
@ $848E label=Wait_ForKeyRelease_ReadKeyboard
  $848E,$03 Start with the first keyboard half-row.
N $8491 Check each of the eight half-rows of the keyboard.
@ $8491 label=Wait_ForKeyRelease_Loop
  $8491,$02 Read from the keyboard;
. #TABLE(default,centre,centre,centre,centre,centre,centre)
. { =h,r2 Port Number | =h,c5 Bit }
. { =h 0 | =h 1 | =h 2 | =h 3 | =h 4 }
. { #N$FE | SHIFT | Z | X | C | V }
. { #N$FD | A | S | D | F | G }
. { #N$FB | Q | W | E | R | T }
. { #N$F7 | 1 | 2 | 3 | 4 | 5 }
. { #N$EF | 0 | 9 | 8 | 7 | 6 }
. { #N$DF | P | O | I | U | Y }
. { #N$BF | ENTER | L | K | J | H }
. { #N$7F | SPACE | SYMBOL SHIFT | M | N | B }
. TABLE#
  $8493,$02,b$01 Keep only bits 0-4.
  $8495,$03 Return if any key in this half-row is being pressed
. (the carry flag will be set).
  $8498,$02 Rotate #REGb left to select the next keyboard half-row.
  $849A,$02 Jump back to #R$8491 until all eight keyboard half-rows have been
. read.
  $849C,$01 Return.

c $849D Initialise New Game
@ $849D label=Initialise_NewGame
D $849D Resets the details of both players, and makes 1UP the active player.
N $849D Clears the 1UP/ 2UP game data for: #LIST
. { #R$8C30 }
. { #R$8C32 }
. { #R$8C35 }
. { #R$8C37 }
. LIST#
  $849D,$03 Start at #R$8C30 (stored in #REGhl), as the player name is
. retained.
  $84A0,$02 Set a counter in #REGb for #N$08 bytes (#N$02 for location, #N$03
. for score, #N$02 for cash balance and #N$01 for player state).
N $84A2 Loop through the player variables and reset them all to #N$00#RAW(,)
. ready for the new game.
@ $84A2 label=Clear_1UPStats_Loop
  $84A2,$02 Write #N$00 to *#REGhl.
  $84A4,$01 Move to the next byte of the player's data.
  $84A5,$02 Decrease counter by one and loop back to #R$84A2 until counter is
. zero.
N $84A7 Set the initial location for when the game starts.
  $84A7,$07 Write #R$8E82 to *#R$8C30.
N $84AE Set the starting cash amount.
  $84AE,$06 Write #N$0250 to *#R$8C35.
N $84B4 Both of the players start with the same details.
  $84B4,$0B Copy #N($0008,$04,$04) bytes of data from #R$8C30 to #R$8C40.
N $84BF Set the active player to 1UP.
  $84BF,$06 Write #R$8C28 to *#R$EFF2.
N $84C5 Set the 1UP default state (and also 2UP if this is a two player game).
  $84C5,$05 Write #EVAL($81,$02,$08) to *#R$8C37.
  $84CA,$06 Return if this is not a two player game.
  $84D0,$04 Write #EVAL($82,$02,$08) to *#R$8C47.
  $84D4,$01 Return.

c $84D5 Select 1 Or 2 Player Game
@ $84D5 label=Select_1Or2PlayerGame
D $84D5 Asks for the name of the first player, then whether there is a second
. player and what their name is.
  $84D5,$03 Call #R$8A71.
N $84D8 Prints "#STR($8BC3)".
  $84D8,$03 Point #REGhl at the message: #R$8BC3.
  $84DB,$03 Point #REGde at where to print it: #N$504A (screen buffer).
  $84DE,$03 Call #R$8A3D.
  $84E1,$03 Point #REGhl at where to draw the underline: #N$506A (screen
. buffer).
  $84E4,$05 #R$8A37 the header with #N$10 character blocks of #N$FF.
N $84E9 Prints "#STR($8BD3)".
  $84E9,$03 Point #REGhl at the message: #R$8BD3.
  $84EC,$03 Point #REGde at where to print it: #N$50E7 (screen buffer).
  $84EF,$03 Call #R$8A3D.
N $84F2 Get the 1UP player's name.
  $84F2,$06 Write #R$8C28 to *#R$EFF2.
  $84F8,$03 Call #R$8548.
  $84FB,$05 Write #EVAL($00,$02,$08) to *#R$EFFB to set this as a 1UP only game.
N $8500 Prints "#STR($8BFE)".
  $8500,$03 Point #REGhl at the message: #R$8BFE.
  $8503,$03 Point #REGde at where to print it: #N$5088 (screen buffer).
  $8506,$03 Call #R$8A3D.
  $8509,$03 Call #R$8519.
  $850C,$01 Return if this is only a 1 player game.
N $850D There is a 2UP player! Get their name and set *#R$EFFB accordingly.
  $850D,$03 Call #R$85CE.
  $8510,$03 Call #R$8548.
  $8513,$05 Write #EVAL($20,$02,$08) to *#R$EFFB to set this as a 2 player game.
  $8518,$01 Return.

c $8519 Select Yes/ No
@ $8519 label=Select_YesOrNo
D $8519 Lets the player switch between "No" and "Yes". The carry flag is clear
. on return if "No" was chosen, and set for "Yes".
  $8519,$03 Call #R$8479.
N $851C Set up to print "#STR($8C10,$03)".
@ $851C label=Select_No
  $851C,$03 Point #REGhl at the message: #R$8C10.
  $851F,$03 Call #R$852F.
  $8522,$02 Jump to #R$8526 if the selection was changed to "Yes".
  $8524,$01 Clear the carry flag to show that "No" was selected.
  $8525,$01 Return.
N $8526 Set up to print "#STR($8C23)".
@ $8526 label=Select_Yes
  $8526,$03 Point #REGhl at the message: #R$8C23.
  $8529,$03 Call #R$852F.
  $852C,$02 Jump to #R$851C if the selection was changed to "No".
  $852E,$01 Return.
N $852F Prints the current choice, and handles the player input.
@ $852F label=Select_GetInput
  $852F,$03 Point #REGde at where to print it: #N$509B (screen buffer).
  $8532,$03 Call #R$8A3D.
N $8535 Keep looping round until the player either chooses, or changes their
. choice.
@ $8535 label=Select_YesOrNo_Loop
  $8535,$05 Call #R$8055 with a count of #N$0A.
  $853A,$03 Call #R$85E7.
  $853D,$01 Copy the control code into #REGa.
  $853E,$02,b$01 Keep only bits 3 and 5.
  $8540,$03 Return if "up" or "down" was pressed, to change the selection.
  $8543,$04 Jump to #R$8535 if there was no input from the player.
N $8547 "Fire", "left" or "right" was pressed, so keep the current choice.
  $8547,$01 Return.

c $8548 Input Player Name
@ $8548 label=Input_PlayerName
D $8548 Lets the active player enter their name, by choosing one letter at a
. time.
N $8548 Prints "#STR($8BE8,$05)".
  $8548,$03 Point #REGhl at the message: #R$8BE8.
  $854B,$03 Point #REGde at where to print it: #N$5088 (screen buffer).
  $854E,$03 Call #R$8A3D.
N $8551 Prints the name of the current player.
  $8551,$03 Point #REGhl at the active player's name, using *#R$EFF2.
  $8554,$03 Point #REGde at where to print it: #N$5091 (screen buffer).
  $8557,$03 Call #R$8A3D.
N $855A Draw an underline to show the "cursor".
  $855A,$03 Point #REGhl at the line below the first character: #N$50B1 (screen
. buffer).
  $855D,$02 Draw the underline.
  $855F,$01 Stash the cursor position on the stack.
  $8560,$04 Stash *#R$EFF2 on the stack.
  $8564,$03 Call #R$8479.
N $8567 Wait for a moment before checking the controls again.
@ $8567 label=Input_PlayerName_Fire
  $8567,$02 Set a count of #N$0A frames in #REGb.
N $8569 Keep the map and the sound going while waiting for the player.
@ $8569 label=Input_PlayerName_Loop
  $8569,$03 Call #R$8055.
  $856C,$03 Call #R$85E7.
  $856F,$05 Jump to #R$8597 if "up" was pressed.
  $8574,$04 Jump to #R$85AB if "down" was pressed.
  $8578,$04 Jump to #R$8567 if anything other than "fire" was pressed.
N $857C "Fire" was pressed, so move on to the next character of the name.
  $857C,$02 Restore the name pointer and the cursor position from the stack.
  $857E,$03 Erase the underline.
  $8581,$03 Return if this was the last character of the name.
  $8584,$03 Draw the underline below the next character.
  $8587,$01 Stash the cursor position on the stack.
  $8588,$01 Move to the next character of the name.
  $8589,$01 Stash the name pointer on the stack.
  $858A,$03 Point #REGhl at the active player's name, using *#R$EFF2.
  $858D,$03 Point #REGde at where to print it: #N$5091 (screen buffer).
  $8590,$03 Call #R$8A3D.
  $8593,$02 Set a longer count of #N$14 frames in #REGb.
  $8595,$02 Jump to #R$8569.
N $8597 "Up" was pressed, so move to the next letter. The order is a space, then
. the letters A-Z.
@ $8597 label=Input_PlayerName_Up
  $8597,$01 Restore the name pointer from the stack.
  $8598,$01 Fetch the current character.
  $8599,$02,b$01 Keep only bits 0-6.
  $859B,$02 Is it a space?
  $859D,$02 The next character would be "A".
  $859F,$02 Jump to #R$85BD if so.
  $85A1,$02 Is it a "Z"?
  $85A3,$02 The next character would be a space.
  $85A5,$02 Jump to #R$85BD if so.
  $85A7,$02 Move to the next letter, and store it in #REGc.
  $85A9,$02 Jump to #R$85BD.
N $85AB "Down" was pressed, so move to the previous letter.
@ $85AB label=Input_PlayerName_Down
  $85AB,$01 Restore the name pointer from the stack.
  $85AC,$01 Fetch the current character.
  $85AD,$02,b$01 Keep only bits 0-6.
  $85AF,$02 Is it an "A"?
  $85B1,$02 The previous character would be a space.
  $85B3,$02 Jump to #R$85BD if so.
  $85B5,$02 Is it a space?
  $85B7,$02 The previous character would be "Z".
  $85B9,$02 Jump to #R$85BD if so.
  $85BB,$02 Move to the previous letter, and store it in #REGc.
N $85BD Write the new character, and print the name again.
@ $85BD label=Input_PlayerName_WriteCharacter
  $85BD,$05 Write the new character to the name, but keep bit 7 as it was, as
. this marks the end of the name.
  $85C2,$01 Stash the name pointer on the stack.
  $85C3,$03 Point #REGhl at the active player's name, using *#R$EFF2.
  $85C6,$03 Point #REGde at where to print it: #N$5091 (screen buffer).
  $85C9,$03 Call #R$8A3D.
  $85CC,$02 Jump to #R$8567.

c $85CE Toggle Players
@ $85CE label=Toggle_Players
D $85CE Makes the other player the active player, and tests if they are still in
. the game.
N $85CE Switch the active player.
  $85CE,$03 Store *#R$EFF2 in #REGhl for the comparison.
N $85D1 Start with comparing against 1UP.
  $85D1,$03 Point #REGde at 1UP's data: #R$8C28.
  $85D4,$05 If the currently active player is not 1UP then jump to #R$85DC
. (which will then set it to 1UP).
N $85D9 Else, set the active player to 2UP.
  $85D9,$03 Point #REGde at 2UP's data: #R$8C38.
N $85DC Sets the active player to *#R$EFF2.
@ $85DC label=Set_Active_Player
  $85DC,$04 Write #REGde to *#R$EFF2.
  $85E0,$04 Move #REGhl #N($000F,$04,$04) bytes to point to the active player
. state.
  $85E4,$02 Is this player still in the game?
  $85E6,$01 Return.

c $85E7 Handler: Controls
@ $85E7 label=Handler_Controls
D $85E7 Checks each of the five controls in turn, using the keys in #R$EFE0.
N $85E7 #TABLE(default,centre,centre,centre)
. { =h Byte | =h Bits | =h Meaning }
. { #N$00 | #EVAL($00,$02,$08) | Right }
. { #N$08 | #EVAL($08,$02,$08) | Down }
. { #N$10 | #EVAL($10,$02,$08) | Left }
. { #N$18 | #EVAL($18,$02,$08) | Up }
. { #N$20 | #EVAL($20,$02,$08) | Fire }
. { #N$28 | #EVAL($28,$02,$08) | No input }
. TABLE#
R $85E7 O:E The control code
  $85E7,$02 Start with the control code for "right".
  $85E9,$03 Point #REGhl at the keys for the active controls in #R$EFE0.
N $85EC Each entry holds the port to read, followed by the bit to test.
@ $85EC label=Handler_Controls_Loop
  $85EC,$01 Load the low byte of the port into #REGc.
  $85ED,$01 Move to the high byte of the port.
  $85EE,$01 Load the high byte of the port into #REGb.
  $85EF,$01 Move to the bit for this control.
  $85F0,$01 Load the bit for this control into #REGd.
  $85F1,$01 Move to the next control in the list.
  $85F2,$02 Read from the port for this control.
N $85F4 Self-modifying code; see #R$840A, #R$840C and #R$8418.
@ $85F4 label=Handler_ControlBits
  $85F4,$01 Will be either "no operation" or "invert the bits".
  $85F5,$01 Keep only the bit for this control.
  $85F6,$01 Return if this control is being pressed.
  $85F7,$04 Move on to the next control code.
  $85FB,$03 Return if all of the controls have been checked, as there was no
. input.
  $85FE,$02 Jump to #R$85EC.

c $8600 Print Header
@ $8600 label=Print_Header
D $8600 Prints the active player's name, score, location and cash at the top of
. the screen.
N $8600 #SIM(start=$8006,stop=$8020)#SIM(start=$8026,stop=$802C)#POKES($8C33,$10)
. #UDGTABLE
. { #SIM(start=$8600,stop=$8665)#SCR$02{$00,$00,$200,$20}(game-header) }
. UDGTABLE#
N $8600 Prints "#STR($8C48)".
  $8600,$03 Point #REGhl at the message: #R$8C48.
  $8603,$03 Point #REGde at where to print it: #N$4001 (screen buffer).
  $8606,$03 Call #R$8A3D.
N $8609 Prints the name of the current player.
  $8609,$03 Point #REGhl at the active player's name, using *#R$EFF2.
  $860C,$03 Point #REGde at where to print it: #N$4011 (screen buffer).
  $860F,$03 Call #R$8A3D.
N $8612 Prints the player's score.
  $8612,$04 Move #REGhl to the most significant byte of the score.
  $8616,$03 Point #REGde at where to print it: #N$4021 (screen buffer).
  $8619,$03 Set the number format in #REGbc.
  $861C,$03 Call #R$9712.
N $861F Prints "#STR($8C66)".
  $861F,$03 Point #REGhl at the message: #R$8C66.
  $8622,$03 Point #REGde at where to print it: #N$4029 (screen buffer).
  $8625,$03 Call #R$8A3D.
N $8628 Prepare to fetch and print the location name.
  $8628,$0A Fetch the player's current location and store it in #REGhl.
  $8632,$02 Move to the map co-ordinates of the location.
  $8634,$03 Load the map co-ordinates into #REGde.
  $8637,$04 Write them to *#R$7805.
N $863B Point #REGhl to the location name, and print it.
  $863B,$04 Move to the location name.
  $863F,$03 Point #REGde at where to print it: #N$402B (screen buffer).
  $8642,$03 Call #R$8A3D.
N $8645 Clear anything left over from a longer name.
  $8645,$03 Count the characters between the end of the name and the cash.
  $8648,$02 Jump to #R$864F if there aren't any.
  $864A,$01 Move the screen buffer address to #REGhl.
  $864B,$01 Store the number of characters in #REGc.
  $864C,$03 Call #R$8A76.
N $864F Prints "#STR($8C26)".
@ $864F label=Print_CashRemaining
  $864F,$03 Point #REGde at where to print it: #N$403A (screen buffer).
  $8652,$03 Point #REGhl at the message: #R$8C26.
  $8655,$03 Call #R$8A3D.
N $8658 Prints the amount of cash remaining for the active player.
  $8658,$07 Point #REGhl at the most significant byte of the player's cash.
  $865F,$03 Set the number format in #REGbc.
  $8662,$03 Call #R$9712.
  $8665,$01 Return.

c $8666 Choose Location Or Take Job
@ $8666 label=Choose_LocationOrTakeJob
D $8666 Lists the places which the active player can fly to from here and what
. each one costs, along with the job at this location if it hasn't been done.
N $8666 #PUSHS #UDGTABLE
. { #SIM(start=$8672,stop=$872A)#SCR$02(choose-location) }
. UDGTABLE# #POPS
  $8666,$05 Call #R$8055 with a count of #N$01.
  $866B,$07 Jump to #R$8666 if bit 0 ("Ticker On/ Off") of *#R$EFFB is set.
  $8672,$03 Call #R$8A61.
N $8675 Prints "#STR($8C68)".
  $8675,$03 Point #REGhl at the message: #R$8C68.
  $8678,$03 Point #REGde at where to print it: #N$504A (screen buffer).
  $867B,$03 Call #R$8A3D.
  $867E,$03 Point #REGhl at where to draw the underline: #N$506A (screen
. buffer).
  $8681,$05 #R$8A37 the header with #N$0B character blocks of #N$FF.
  $8686,$03 Point #REGhl at where to draw the underline: #N$5078 (screen
. buffer).
  $8689,$05 #R$8A37 the header with #N$04 character blocks of #N$FF.
  $868E,$05 Initialise *#R$7811 to #N$80.
  $8693,$0A Load the active player's current location into #REGbc (using either
. *#R$8C30 or *#R$8C40).
  $869D,$01 Stash the active player's current location on the stack.
  $869E,$06 Move the pointer in #REGix by #N($0002,$04,$04).
  $86A4,$06 Load the current location's map co-ordinates into #REGhl.
  $86AA,$03 Write the current location's map co-ordinates to *#R$7805.
N $86AD Prints each destination (and cost) to the screen.
  $86AD,$03 Set the increment value in #REGbc so #REGix will point to the first
. flight destination from where the player is located.
N $86B0 Each destination is a location address followed by its cost.
@ $86B0 label=Print_Destinations_Loop
  $86B0,$02 Move the pointer in #REGix by the increment value in #REGbc.
  $86B2,$06 Fetch the destination and store it in #REGhl.
  $86B8,$05 Jump to #R$86F9 if all destinations have been printed.
  $86BD,$04 Move the pointer in #REGhl to the destination name, the data before
. the name string is always #N($0011,$04,$04) bytes.
N $86C1 Load the screen position for printing into #REGde.
  $86C1,$02 Set the high byte of the screen buffer address.
  $86C3,$03 Fetch the current line from *#R$7811.
  $86C6,$02,b$01 Set bits 0 and 3 (column #N$09).
  $86C8,$01 Store the low byte of the screen buffer address in #REGe.
N $86C9 Print the destination location name to the screen.
  $86C9,$03 Call #R$8A3D.
N $86CC Calculate where to print the cost.
  $86CC,$01 Fetch the low byte of the screen buffer address.
  $86CD,$02,b$01 Keep only bits 5-7 (the line).
  $86CF,$02,b$01 Set bits 3-4 (column #N$18).
  $86D1,$01 Store the low byte of the screen buffer address in #REGe.
  $86D2,$02,b$01 Keep only bits 5-7 (the line).
  $86D4,$05 Move down one line, and write this to *#R$7811 for the next
. destination.
  $86D9,$02 Stash the destination pointer on the stack.
  $86DB,$03 Copy the destination pointer to #REGhl (using the stack).
  $86DE,$03 Move #REGhl to the most significant byte of the cost, ready for
. printing.
  $86E1,$03 Set the number format in #REGbc.
  $86E4,$03 Call #R$9712.
  $86E7,$02 Restore the destination pointer from the stack.
  $86E9,$05 Move the printing position in #REGde back to the start of the cost.
N $86EE Now print "#STR($8C26)".
  $86EE,$03 Point #REGhl at the message: #R$8C26.
  $86F1,$03 Call #R$8A3D.
  $86F4,$03 Set the increment in #REGbc to point to the next destination.
  $86F7,$02 Jump to #R$86B0.
N $86F9 Now deduce if the current location has a playable game or not.
@ $86F9 label=Print_Destinations_Done
  $86F9,$01 Restore the current location into #REGhl (from the stack).
  $86FA,$05 Move #REGhl to this location's "state" and load the state into
. #REGa.
  $86FF,$0B Jump to #R$870B if *#R$EFF2 is pointing to #R$8C28 (is this
. 1UP?).
N $870A This is 2UP, so shift the location state right through two positions.
  $870A,$01 Move 2UP's bit down into bit 0.
N $870B Bit 0 is now the one for the active player, whichever player that is.
@ $870B label=Shift_LocationState
  $870B,$01 Set the carry flag if this player has completed the sub-game at this
. location.
  $870C,$02 There is no job to choose, so the last choice will be one line up.
N $870E Decide which message to print; "#STR($8C7A)" or "#STR($8C87)".
  $870E,$03 Point #REGhl at the message: #R$8C7A.
  $8711,$02 Jump to #R$8718 if the game at this location has already been
. completed.
  $8713,$02 The job is the last choice, so stay on this line.
  $8715,$03 Point #REGhl at the message: #R$8C87.
N $8718 Calculate where to print the messaging.
@ $8718 label=Print_JobMessaging
  $8718,$03 Fetch the current line from *#R$7811.
  $871B,$02,b$01 Set bits 1 and 3 (column #N$0A).
  $871D,$03 Store the screen buffer address in #REGde.
  $8720,$02,b$01 Keep only bits 5-7 (the line).
  $8722,$04 Write the line of the last choice to *#R$7811.
  $8726,$01 Stash the line adjustment on the stack.
N $8727 Print either "#STR($8C7A)" or "#STR($8C87)" to the screen.
  $8727,$03 Call #R$8A3D.
  $872A,$01 Restore the line adjustment from the stack.
  $872B,$03 Return if the player can choose the job.
N $872E There isn't a job here, so the player has to be able to fly somewhere.
  $872E,$04 Point #REGix at the active player's data, using *#R$EFF2.
  $8732,$03 Call #R$894F.
  $8735,$01 Return if the player can afford the "cheapest" destination.
N $8736 The active player can't afford to fly anywhere.
  $8736,$04 Mark the player as being out of the game.
  $873A,$05 Call #R$8055 with a count of #N$64.
  $873F,$03 Call #R$8A61.
  $8742,$03 Call #R$823B.
  $8745,$01 Discard the return address, as this jumps back to the main loop
. instead.
  $8746,$03 Jump to #R$8903.

c $8749 Handler: Location Choice
@ $8749 label=Handler_LocationChoice
D $8749 Moves the arrow up and down the list of choices, then either pays for a
. flight or starts the job.
  $8749,$03 Fetch the current line from *#R$7811.
  $874C,$02,b$01 Set bit 3 (column #N($08), for the arrow).
  $874E,$01 Store the position of the last choice in #REGc.
  $874F,$05 Initialise *#R$7811 with #N$88 (the first choice).
  $8754,$01 Stash the position of the last choice on the stack.
  $8755,$03 Call #R$8830.
  $8758,$03 Call #R$8479.
N $875B Loop round until player input is detected.
@ $875B label=Handler_LocationChoice_InputLoop
  $875B,$05 Call #R$8055 with a count of #N$0A.
  $8760,$03 Call #R$85E7.
  $8763,$06 Jump to #R$87F8 if "up" was pressed.
  $8769,$05 Jump to #R$880F if "down" was pressed.
  $876E,$04 Jump to #R$875B if anything other than "fire" was pressed.
N $8772 Process the player pressing "fire".
  $8772,$04 Point #REGix at the active player's data, using *#R$EFF2.
  $8776,$06 Fetch the player's current location and store it in #REGhl.
  $877C,$03 Set the increment between destinations in #REGbc.
  $877F,$04 Set the selected position from *#R$7811 in #REGe.
  $8783,$02 Set the position of the top destination in #REGa.
N $8785 Count down the list, one line at a time, until it reaches the arrow.
@ $8785 label=Calculate_SelectedDestination_Loop
  $8785,$01 Move #REGhl to the next destination.
  $8786,$03 Jump to #R$878D if this is the selected position.
  $8789,$02 Move down one line.
  $878B,$02 Jump to #R$8785.
N $878D Destination has been found.
@ $878D label=Calculate_SelectedDestination_Found
  $878D,$01 Fetch the low byte of the destination.
  $878E,$01 Move to the high byte of the destination.
  $878F,$06 Jump to #R$883C if this isn't a destination, as the player chose the
. job.
  $8795,$01 Fetch the high byte of the destination.
  $8796,$01 Move to the cost of this trip.
  $8797,$01 Fetch the low byte of the cost.
  $8798,$01 Stash the pointer to the cost on the stack.
  $8799,$02 Fetch the high byte of the cost.
  $879B,$06 Load the player's cash balance into #REGhl.
  $87A1,$05 Jump to #R$87DF if the player's cash balance is lower than the cost
. of this trip.
N $87A6 The player can afford the trip, so continue.
  $87A6,$06 Update the player's current destination with the new destination.
  $87AC,$04 Move #REGhl to point to the co-ordinates of the destination.
  $87B0,$03 Load the map co-ordinates into #REGbc.
  $87B3,$04 Write the map co-ordinates to *#R$7807.
N $87B7 Spent the money on the air fare.
  $87B7,$08 Store a pointer to the player's cash balance in #REGde.
  $87BF,$01 Restore the pointer to the cost of this trip from the stack into
. #REGhl.
  $87C0,$05 Call #R$96FE with #N$02 bytes to process.
N $87C5 Print the updated cash balance to the screen.
  $87C5,$02 Move the cash balance pointer back to the most significant byte, as
. #R$96FE left it after the end, and store it in #REGhl.
  $87C7,$03 Point #REGde at where to print it: #N$403B (screen buffer).
  $87CA,$03 Set the number format in #REGbc.
  $87CD,$03 Call #R$9712.
  $87D0,$01 Discard the position of the last choice.
  $87D1,$05 Set bit 7 ("Flying To New Destination") of *#R$EFFA.
  $87D6,$03 Call #R$823B.
  $87D9,$03 Call #R$8A61.
  $87DC,$03 Jump to #R$896C.
N $87DF Prints "#STR($8C10)#STR($8C13)#STR($8C1C)".
@ $87DF label=Print_NotEnoughMoneyToFly
  $87DF,$01 Discard the pointer to the cost.
N $87E0 Prints "#STR($8C10)".
  $87E0,$03 Point #REGhl at the message: #R$8C10.
  $87E3,$03 Point #REGde at where to print it: #N$50A3 (screen buffer).
  $87E6,$03 Call #R$8A3D.
N $87E9 Prints "#STR($8C13)".
  $87E9,$03 Point #REGde at where to print it: #N$50C0 (screen buffer).
  $87EC,$03 Call #R$8A3D.
N $87EF Prints "#STR($8C1C)".
  $87EF,$03 Point #REGde at where to print it: #N$50E1 (screen buffer).
  $87F2,$03 Call #R$8A3D.
  $87F5,$03 Jump to #R$875B.
N $87F8 Process the player pressing "up".
@ $87F8 label=Process_LocationChoiceInput_Up
  $87F8,$03 Call #R$8824.
  $87FB,$01 Restore the position of the last choice from the stack.
  $87FC,$07 Jump to #R$8821 if the arrow is already at the first choice.
  $8803,$02 Move up one line.
N $8805 Show the arrow beside the new choice.
@ $8805 label=Update_DestinationChoice
  $8805,$03 Write the new position to *#R$7811.
  $8808,$01 Stash the position of the last choice on the stack.
  $8809,$03 Call #R$8830.
  $880C,$03 Jump to #R$875B.
N $880F Process the player pressing "down".
@ $880F label=Process_LocationChoiceInput_Down
  $880F,$03 Call #R$8824.
  $8812,$01 Restore the position of the last choice from the stack.
  $8813,$06 Jump to #R$881D if the arrow is already at the last choice.
  $8819,$02 Move down one line.
  $881B,$02 Jump to #R$8805.
N $881D Set the cursor position back to the initial "top" choice.
@ $881D label=LocationChoice_BackToTop
  $881D,$02 Set the position of the first choice.
  $881F,$02 Jump to #R$8805.
N $8821 Already at the top choice, so wrap around to the bottom one.
@ $8821 label=LocationChoice_MoveChoice
  $8821,$01 Fetch the position of the last choice.
  $8822,$02 Jump to #R$8805.

c $8824 Erase Arrow Symbol
@ $8824 label=Erase_ArrowSymbol
D $8824 Prints a space over the arrow.
N $8824 *#R$7811 holds the low byte of the screen address, which is always in
. the bottom third of the screen.
  $8824,$06 Point #REGde at the arrow on the screen, using *#R$7811.
  $882A,$03 Using the empty space/ terminator at the end of #R$8BB1, point
. #REGhl to #R$8BB1(#N$8BB9).
  $882D,$03 Jump to #R$8A3D.

c $8830 Print Arrow Symbol
@ $8830 label=Print_ArrowSymbol
D $8830 Prints the arrow next to the current choice.
N $8830 *#R$7811 holds the low byte of the screen address, which is always in
. the bottom third of the screen.
  $8830,$06 Point #REGde at where to print the arrow, using *#R$7811.
  $8836,$03 Point #REGhl at the arrow: #R$8C27.
  $8839,$03 Jump to #R$8A3D.

c $883C Handler: Sub-Game
@ $883C label=Handler_SubGame
D $883C Runs the sub-game for the current location, then updates the player's
. score and cash and works out what happens to them next.
  $883C,$01 Discard the position of the bottom choice.
  $883D,$07 Load a pointer to the current player's score and cash balance into
. #REGhl. The active player reference is via *#R$EFF2.
  $8844,$08 Copy the #N($0005,$04,$04) bytes of data for the score and cash
. balance from *#REGhl to *#R$EFF4/ *#R$EFF7.
  $884C,$03 Write #N$00 to *#R$EFF9.
  $884F,$05 Write #N$00 to *#R$EFFF, to stop the tune.
  $8854,$03 Call #R$9052.
N $8857 The sub-game has finished.
N $8857 #HTML(#AUDIO0(tune.wav)(#INCLUDE(Tune)))
  $8857,$05 Write #N$01 to *#R$EFFF, to start the tune again.
  $885C,$04 Point #REGix at the active player's data, using *#R$EFF2.
M $8860,$12 Copy the three bytes of *#R$EFF4 to the current player's score
. storage.
  $8860,$03 #REGa=*#R$EFF4.
  $8863,$03 Write #REGa to *#REGix+#N$0A.
  $8866,$03 #REGa=*#R$EFF5.
  $8869,$03 Write #REGa to *#REGix+#N$0B.
  $886C,$03 #REGa=*#R$EFF6.
  $886F,$03 Write #REGa to *#REGix+#N$0C.
N $8872 Work out the profit, by subtracting the cash which the player started
. with from the cash they have now.
  $8872,$07 Load a pointer to the current player's cash balance into #REGhl.
  $8879,$03 Point #REGde at the cash they have now: #R$EFF7.
  $887C,$05 Stash the cash they have now on the stack.
  $8881,$02 Set a counter in #REGb for #N$02 bytes.
  $8883,$03 Call #R$96FE.
  $8886,$01 Restore the cash they have now from the stack.
  $8887,$06 Write it to the current player's cash balance.
  $888D,$02 Jump to #R$88AB if the sub-game cash is lower than the player's
. previous cash balance.
N $888F See
. #POKE(game_doesnt_end_when_cash_is_0000,Game Doesn't End When Cash is £0000).
  $888F,$08 Jump to #R$88AB if the profit at *#R$EFF7 is zero.
N $8897 The player made a profit, so add it to their score as bonus points.
  $8897,$04 Move #REGhl back by #N$05 bytes, to the player's score.
  $889B,$04 Set #REGde to the player's score, and #REGhl to #R$EFF7.
  $889F,$02 Set a counter in #REGb for #N$03 bytes.
  $88A1,$03 Call #R$9708.
  $88A4,$05 Set bit 1 ("Has Bonus Points?") of *#R$EFFA.
  $88A9,$02 Reset bit 0 ("Location Cleaned Up"), as the message for the bonus
. points covers this too.
N $88AB Did the player leave for any other reason than finishing the job?
@ $88AB label=Handler_SubGame_CheckOutcome
  $88AB,$03 Point #REGhl at the game state: #R$EFFA.
  $88AE,$05 Call #R$894F if the player isn't "stranded".
  $88B3,$01 Fetch the game state.
  $88B4,$02,b$01 Keep only bits 2-5.
  $88B6,$02 Jump to #R$88CD if nothing went wrong.
  $88B8,$02,b$01 Keep only bit 2.
  $88BA,$02 Jump to #R$88C2 if the player was deported.
  $88BC,$04 Mark the player as being out of the game.
  $88C0,$02 Jump to #R$88FC.
N $88C2 Trashman was deported, so send the player back to #R$8E82.
@ $88C2 label=Handler_SubGame_Deported
  $88C2,$03 Load the address of the location, #R$8E82, into #REGbc.
  $88C5,$06 Write this to the player's current location.
  $88CB,$02 Jump to #R$88FC.
N $88CD Nothing went wrong, so the location has been completed.
@ $88CD label=Handler_SubGame_Completed
  $88CD,$03 Fetch the player's state.
  $88D0,$02,b$01 Keep only bits 0-1 (which player this is).
  $88D2,$06 Fetch the player's current location and store it in #REGhl.
  $88D8,$04 Move to the state of the location.
  $88DC,$01 Store the player's bit in #REGc.
  $88DD,$02 Flip the player's bit in the state of the location.
N $88DF Has this player completed every location now?
  $88DF,$03 Point #REGhl at the state of the first location: #R$8E92.
  $88E2,$03 The next state is #N($0011,$04,$04) bytes after the end of each
. name.
  $88E5,$02 Set a counter in #REGb for #N$0E locations.
N $88E7 One location which hasn't been completed is enough to carry on playing.
@ $88E7 label=Handler_SubGame_CheckCompleted_Loop
  $88E7,$02 Test the player's bit in the state of this location.
  $88E9,$02 Jump to #R$88FC if they haven't completed it.
N $88EB The names have different lengths, so look for the end of this one.
@ $88EB label=Handler_SubGame_SkipName_Loop
  $88EB,$05 Move forward one byte at a time until the end of the location name
. (when bit 7 is set).
  $88F0,$01 Move to the state of the next location.
  $88F1,$02 Decrease the location counter by one and loop back to #R$88E7 until
. it is zero.
  $88F3,$05 Set bit 6 ("Completed All Locations") of *#R$EFFA.
  $88F8,$04 Mark the player as being out of the game.
N $88FC The result is known now, so go back to the map.
@ $88FC label=Handler_SubGame_ShowMap
  $88FC,$01 Discard the return address, as this jumps back to the main loop
. instead.
  $88FD,$03 Call #R$8146.
  $8900,$03 Call #R$8600.
N $8903 Tell the player what happened, and wait for the ticker to finish.
@ $8903 label=Handler_SubGame_ShowOutcome
  $8903,$03 Call #R$823B.
N $8906 Keep the ticker moving until the whole message has been shown.
@ $8906 label=Handler_SubGame_Ticker_Loop
  $8906,$05 Call #R$8055 with a count of #N$01.
  $890B,$07 Jump back to #R$8906 while the ticker is still on.
N $8912 It's the other player's turn, if they are still in the game.
  $8912,$04 Point #REGix at the active player's data, using *#R$EFF2.
  $8916,$07 Call #R$8A84 if this player is out of the game.
  $891D,$03 Call #R$85CE.
  $8920,$03 Jump to #R$802C if the newly active player is still in the game.
  $8923,$03 Call #R$85CE.
  $8926,$03 Jump to #R$802C if the newly active player is still in the game.
N $8929 There is nobody left, so the game is over.
  $8929,$08 Call #R$8AE1 if the high scores haven't just been shown (bit 6 of
. *#R$EFFB is not set).
  $8931,$03 Call #R$8A61.
N $8934 Prints "#STR($8E34)".
  $8934,$03 Point #REGhl at the message: #R$8E34.
  $8937,$03 Point #REGde at where to print it: #N$5069 (screen buffer).
  $893A,$03 Call #R$8A3D.
N $893D Prints "#STR($8E45)".
  $893D,$03 Point #REGhl at the message: #R$8E45.
  $8940,$03 Point #REGde at where to print it: #N$5089 (screen buffer).
  $8943,$03 Call #R$8A3D.
  $8946,$03 Call #R$8519.
  $8949,$03 Jump to #R$800F if "Yes" was selected.
  $894C,$03 Jump to #R$8026.

c $894F Check Flight Affordability
@ $894F label=Check_FlightAffordability
D $894F Tests if the player has enough cash for the first destination in the
. list for their current location.
R $894F IX The active player; either #R$8C28 or #R$8C38
  $894F,$06 Fetch the player's current location and store it in #REGhl.
  $8955,$04 Move #REGhl by #N($0006,$04,$04) to point to the destination cost.
  $8959,$03 Load the cost of this destination into #REGde.
  $895C,$06 Load the active player's cash balance into #REGhl.
N $8962 See
. #POKE(game_doesnt_end_when_cash_is_0000,Game Doesn't End When Cash is £0000).
  $8962,$03 Subtract the cost of the destination from the active player's cash
. balance.
  $8965,$04 Return if the player can afford the "cheapest" destination.
N $8969 Else, the player is stuck in their current destination. Set the flag
. for this.
  $8969,$02 Set bit 5 ("Can't Afford To Fly") of *#R$EFFA.
  $896B,$01 Return.

c $896C Calculate Flight Path
@ $896C label=Calculate_FlightPath
D $896C Works out how far the flight is along each axis and which way to go,
. ready for #R$899C.
  $896C,$03 Load the current position into #REGhl, from *#R$7805.
  $896F,$04 Load the destination into #REGde, from *#R$7807.
N $8973 Calculate the X distance and direction.
  $8973,$02 Subtract the destination X from the current X.
  $8975,$02 Assume moving left (negative X direction).
  $8977,$03 If the result is positive, skip negation and jump to #R$897E.
  $897A,$02 Negate #REGa if it's negative.
  $897C,$02 Moving right (positive X direction).
N $897E #REGa is now the X distance, whichever way the flight goes.
@ $897E label=Store_Absolute_X_Difference
  $897E,$01 Store absolute X difference in #REGc.
N $897F Calculate the Y distance and direction.
  $897F,$02 Subtract the destination Y from the current Y.
  $8981,$02 Assume moving up (negative Y direction).
  $8983,$02 If result is non-negative, skip negation and jump to #R$8989.
  $8985,$02 Negate #REGa if it's negative.
  $8987,$02 Moving down (positive Y direction).
N $8989 #REGa is now the Y distance, whichever way the flight goes.
@ $8989 label=Store_Absolute_Y_Difference
  $8989,$01 Store absolute Y difference in #REGb.
N $898A Store the calculated distances and directions.
  $898A,$04 Write #REGbc to *#R$7801.
  $898E,$04 Write #REGbc to *#R$7809.
  $8992,$04 Write #REGde to *#R$7803.
  $8996,$05 Set bit 1 ("Flight Path In-Progress") of *#R$EFFB.
  $899B,$01 Return.

c $899C Handler: Flight Path
@ $899C label=Handler_FlightPath
D $899C This routine uses Bresenham's line algorithm to plot a point between
. the source and destination co-ordinates to show Trashman travelling from one
. location to another.
  $899C,$02 Wait for one frame at a time.
N $899E #HTML(#AUDIO0(tune.wav)(#INCLUDE(Tune)))
  $899E,$05 Set bit 0 ("start the tune") of *#R$EFFF, so that it plays again if
. it has finished.
  $89A3,$03 Call #R$8055.
  $89A6,$03 Fetch the frame count from *#R$EFFC.
  $89A9,$02,b$01 Keep only bits 0-3.
  $89AB,$04 Jump to #R$899C until it's time to move, which is once every #N$10
. frames.
  $89AF,$04 Load the X and Y counters into #REGc and #REGb, from *#R$7801.
  $89B3,$04 Load the X and Y directions into #REGe and #REGd, from *#R$7803.
  $89B7,$03 Load the current position into #REGhl, from *#R$7805.
  $89BA,$04 Jump to #R$89D7 if the X counter (#REGc) is lower than the Y counter
. (#REGb).
N $89BE The X counter is the higher of the two, so move along the X axis.
  $89BE,$02 Subtract the Y counter from the X counter.
  $89C0,$03 Move one step in the X direction.
  $89C3,$04 Reset the Y counter to the Y distance, using *#R$780A.
N $89C7 Is a step in the Y direction due as well?
  $89C7,$03 Jump to #R$89F1 if the Y counter is lower than the X counter.
  $89CA,$02 Subtract the X counter from the Y counter.
  $89CC,$04 Reset the X counter to the X distance, using *#R$7809.
  $89D0,$05 Move one step in the Y direction, using *#R$7804.
  $89D5,$02 Jump to #R$89F1.
N $89D7 The Y counter is the higher of the two, so move along the Y axis.
@ $89D7 label=FlightPath_Move_Y_Axis
  $89D7,$03 Subtract the X counter from the Y counter.
  $89DA,$03 Move one step in the Y direction.
  $89DD,$04 Reset the X counter to the X distance, using *#R$7809.
  $89E1,$03 Jump to #R$89F1 if the X counter is lower than the Y counter.
  $89E4,$02 Subtract the Y counter from the X counter.
  $89E6,$04 Reset the Y counter to the Y distance, using *#R$780A.
  $89EA,$05 Move one step in the X direction, using *#R$7803.
  $89EF,$02 Jump to #R$89F1.
N $89F1 Update position and check if destination reached.
@ $89F1 label=FlightPath_CheckArrived
  $89F1,$03 Write new X/ Y co-ordinates to *#R$7805.
  $89F4,$04 Write the updated counters to *#R$7801.
  $89F8,$07 Compare current position with destination.
  $89FF,$02 Jump to #R$899C until destination is reached.
  $8A01,$05 Reset bit 1 ("Flight Path In-Progress") of *#R$EFFB.
  $8A06,$01 Return.

c $8A07 Toggle Map Point
@ $8A07 label=Toggle_MapPoint
D $8A07 Flips one pixel on the world map.
R $8A07 HL Map co-ordinates
N $8A07 Work out which pixel to use inside the byte.
  $8A07,$01 Fetch the X co-ordinate.
  $8A08,$02,b$01 Keep only bits 0-2.
  $8A0A,$01 Store the pixel offset in #REGb.
  $8A0B,$02 Start with the leftmost pixel.
  $8A0D,$02 Jump to #R$8A12 if the pixel offset is zero.
N $8A0F Move along to the right pixel.
@ $8A0F label=Toggle_MapPoint_Mask_Loop
  $8A0F,$01 Rotate the pixel right by one position.
  $8A10,$02 Decrease the pixel offset by one and loop back to #R$8A0F until it
. is zero.
N $8A12 Convert the co-ordinates to a screen buffer address.
@ $8A12 label=Toggle_MapPoint_Address
  $8A12,$01 Store the pixel in #REGe.
  $8A13,$01 Fetch the Y co-ordinate.
  $8A14,$02,b$01 Keep only bits 0-2 (the pixel line).
  $8A16,$01 Store the pixel line in #REGd.
  $8A17,$06 Rotate the Y co-ordinate right three positions.
  $8A1D,$01 Fetch the result.
  $8A1E,$02,b$01 Keep only bits 3-4 (the third of the screen).
  $8A20,$02,b$01 Set bit 6, for the start of the screen buffer.
  $8A22,$01 Merge in the pixel line.
  $8A23,$0C Rotate #REGhl right three positions, so that #REGl holds the
. character row and the column.
  $8A2F,$01 Store the high byte of the address in #REGh.
N $8A30 Toggle the pixel.
  $8A30,$03 Flip the pixel at *#REGhl.
  $8A33,$03 Return with #REGa set to #N($01), and the zero flag not set.
  $8A36,$01 Return.

c $8A37 Draw Underline
@ $8A37 label=Draw_Underline
D $8A37 Draws a solid line, one character block at a time.
R $8A37 B Number of locations to write #N$FF to
R $8A37 HL Screen buffer address
  $8A37,$02 Write #N$FF to *#REGhl.
  $8A39,$01 Move to the next character block.
  $8A3A,$02 Decrease counter by one and loop back to #R$8A37 until counter is
. zero.
  $8A3C,$01 Return.

c $8A3D Print String
@ $8A3D label=Print_String
D $8A3D Prints a string in the game's own font. The last character of the string
. has bit 7 set.
R $8A3D HL Pointer to string
R $8A3D DE Screen buffer location
  $8A3D,$01 Fetch a character from the string pointer and store it in #REGa.
  $8A3E,$01 Stash the string pointer on the stack.
  $8A3F,$02,b$01 Strip off the termination bit.
N $8A41 Fetch the font UDG for the current character.
  $8A41,$03 Create an offset in #REGhl.
  $8A44,$03 Letter UDGs are #N$08 bytes, so multiply #REGhl by #N$08.
  $8A47,$04 Add #R$F840 to #REGhl to reference the UDG for the current letter
. in the string.
N $8A4B Now print it to the screen buffer.
  $8A4B,$03 Call #R$8A56.
  $8A4E,$01 Restore the string pointer from the stack.
  $8A4F,$01 Increment the screen buffer pointer by one.
  $8A50,$02 Test for the termination bit in the current letter *#REGhl.
  $8A52,$01 Increment the string pointer by one.
  $8A53,$02 Jump to #R$8A3D until the terminator bit is found.
  $8A55,$01 Return.
N $8A56 Printing routine.
@ $8A56 label=Print_Character
  $8A56,$02 Set a counter in #REGb of #N($08), for the number of bytes in a
. letter UDG.
  $8A58,$01 Stash the screen buffer pointer on the stack.
N $8A59 Copy one line of the character at a time.
@ $8A59 label=Print_Character_Loop
  $8A59,$01 Fetch the letter UDG byte from *#REGhl...
  $8A5A,$01 ...and write it to the screen buffer using the position stored in
. *#REGde.
  $8A5B,$01 Increment the letter UDG pointer by one.
  $8A5C,$01 Move down one pixel line in the screen buffer.
  $8A5D,$02 Decrease the UDG byte counter by one and loop back to #R$8A59 until
. the letter has been printed to the screen.
  $8A5F,$01 Restore the screen buffer pointer from the stack.
  $8A60,$01 Return.

c $8A61 Clear Menu Screen Areas
@ $8A61 label=Clear_MenuScreenAreas
D $8A61 Clears the parts of the screen which the menus use, leaving the rest of
. the map alone.
N $8A61 #PUSHS #FOR$4000,$57FF||n|#POKESn,$FF||#FOR$5800,$5AFF||n|#POKESn,$47||
. #SIM(start=$800F,stop=$8012)
. #UDGTABLE { #SCR$02(clear-screen-01) } UDGTABLE#
. #POPS
  $8A61,$03 Point #REGhl at the header line: #N$5049 (screen buffer).
  $8A64,$02 Set a counter in #REGc for #N$13 characters.
  $8A66,$03 Call #R$8A76.
  $8A69,$03 Point #REGhl at the line below it: #N$5069 (screen buffer).
  $8A6C,$02 Set a counter in #REGc for #N$13 characters.
  $8A6E,$03 Call #R$8A76.
N $8A71 #PUSHS #FOR$4000,$57FF||n|#POKESn,$FF||#FOR$5800,$5AFF||n|#POKESn,$47||
. #SIM(start=$8A71,stop=$8A83)
. #UDGTABLE { #SCR$02(clear-screen-02) } UDGTABLE#
. #POPS
@ $8A71 label=Clear_BottomScreenArea
  $8A71,$03 Point #REGhl at the rest of the menu: #N$5088 (screen buffer).
  $8A74,$02 Set a counter in #REGc for #N$77 characters, which is the rest of
. the screen.
N $8A76 Clear #REGc characters, starting from the screen buffer address in
. #REGhl.
@ $8A76 label=Clear_ScreenArea
  $8A76,$02 Set a counter in #REGb for #N$08 pixel lines.
  $8A78,$01 Stash the screen buffer address on the stack.
N $8A79 Every pixel line of the character is cleared.
@ $8A79 label=Clear_ScreenArea_Loop
  $8A79,$02 Clear this pixel line.
  $8A7B,$01 Move down one pixel line.
  $8A7C,$02 Decrease the pixel line counter by one and loop back to #R$8A79
. until it is zero.
  $8A7E,$01 Restore the screen buffer address from the stack.
  $8A7F,$01 Move one character to the right.
  $8A80,$03 Decrease the character counter by one and jump back to #R$8A76 until
. it is zero.
  $8A83,$01 Return.

c $8A84 Update High Score Table
@ $8A84 label=Update_HighScoreTable
D $8A84 Adds the active player to the high score table, if their score is high
. enough.
N $8A84 #PUSHS
. #POKES$8E08,$50;$8E09,$4F;$8E0A,$42;$8E11,$02
. #POKES$8E13,$52;$8E14,$41;$8E15,$4E;$8E1C,$01
. #UDGTABLE { #SIM(start=$8AE1,stop=$8B1B)#SCR$02(high-scores) } UDGTABLE# #POPS
N $8A84 Compare the player's score with each entry in the table. The scores are
. three bytes long, and the most significant byte is the last one.
  $8A84,$02 Set a counter in #REGb for #N$04 entries.
  $8A86,$04 Point #REGix at the first high score entry: #R$8E08.
N $8A8A Look for the first entry which the player has beaten.
@ $8A8A label=Update_HighScoreTable_Loop
  $8A8A,$07 Point #REGhl at the most significant byte of the player's score.
  $8A91,$06 Jump to #R$8AA4 if this is equal to or higher than the entry's.
N $8A97 The player's score is too low for this entry.
@ $8A97 label=Update_HighScoreTable_NextEntry
  $8A97,$05 Move to the next entry.
  $8A9C,$02 Decrease the entry counter by one and loop back to #R$8A8A until it
. is zero.
  $8A9E,$05 Reset bit 6 ("High Scores Shown") of *#R$EFFB.
  $8AA3,$01 Return.
N $8AA4 The upper digits are at least as high, so compare the lower digits.
@ $8AA4 label=Update_HighScoreTable_CompareLowerDigits
  $8AA4,$02 Jump to #R$8AB8 if the player's upper digits are higher.
  $8AA6,$01 Move to the middle byte of the player's score.
  $8AA7,$06 Jump to #R$8A97 if this is lower than the entry's.
  $8AAD,$02 Jump to #R$8AB8 if it is higher than the entry's.
  $8AAF,$01 Move to the least significant byte of the player's score.
  $8AB0,$06 Jump to #R$8A97 if this is lower than the entry's.
  $8AB6,$02 Jump to #R$8A97 if the scores are the same.
N $8AB8 The player's score goes here. Move all of the entries from here onwards
. down by one to make room, which loses the last one.
@ $8AB8 label=Update_HighScoreTable_MakeRoom
  $8AB8,$01 Count the entries which need to move.
  $8AB9,$02 Jump to #R$8ACA if there aren't any, as this is the last entry.
  $8ABB,$02 Start from zero.
N $8ABD Multiply the number of entries by the length of an entry.
@ $8ABD label=Update_HighScoreTable_MakeRoom_Loop
  $8ABD,$02 Add the length of one entry.
  $8ABF,$02 Decrease the entry counter by one and loop back to #R$8ABD until it
. is zero.
  $8AC1,$01 Store the number of bytes to move in #REGc.
  $8AC2,$03 Copy from the last byte of the third entry (#R$8E1E(#N$8E28)).
  $8AC5,$03 Copy to the last byte of the fourth entry (#R$8E29(#N$8E33)).
  $8AC8,$02 Move the entries, working backwards as the two areas overlap.
N $8ACA Write the player's name and score to the table.
@ $8ACA label=Update_HighScoreTable_WriteEntry
  $8ACA,$03 Copy the entry pointer to #REGde (using the stack).
  $8ACD,$03 Point #REGhl at the active player's name, using *#R$EFF2.
  $8AD0,$05 Copy the player's name (#N($0008,$04,$04) bytes).
  $8AD5,$02 Skip over the player's location.
  $8AD7,$05 Copy the player's score (#N($0003,$04,$04) bytes).
  $8ADC,$05 Set bit 6 ("High Scores Shown") of *#R$EFFB.
N $8AE1 Display the high score table.
@ $8AE1 label=Display_HighScoreTable
  $8AE1,$03 Call #R$8A61.
N $8AE4 Prints "#STR($8DF9)".
  $8AE4,$03 Point #REGhl at the message: #R$8DF9.
  $8AE7,$03 Point #REGde at where to print it: #N$5049 (screen buffer).
  $8AEA,$03 Call #R$8A3D.
  $8AED,$03 Point #REGhl at where to draw the underline: #N$5069 (screen
. buffer).
  $8AF0,$05 #R$8A37 the header with #N$0F character blocks of #N$FF.
  $8AF5,$02 Set a counter in #REGb for #N$04 entries.
N $8AF7 Cycle through each high score and print the details.
  $8AF7,$03 Point #REGhl at the first high score entry: #R$8E08.
  $8AFA,$03 Point #REGde at where to print it: #N$5089 (screen buffer).
N $8AFD Print the name, followed by the score.
@ $8AFD label=Print_HighScore_Loop
  $8AFD,$03 Stash the entry counter, the entry pointer and the screen buffer
. address on the stack.
  $8B00,$03 Call #R$8A3D.
  $8B03,$02 Leave a gap of two characters after the name.
  $8B05,$02 Move #REGhl to the most significant byte of the score.
  $8B07,$03 Set the number format in #REGbc.
  $8B0A,$03 Call #R$9712.
  $8B0D,$01 Restore the screen buffer address from the stack.
  $8B0E,$05 Move down one character row.
  $8B13,$01 Restore the entry pointer from the stack.
  $8B14,$04 Move to the next entry.
  $8B18,$01 Restore the entry counter from the stack.
  $8B19,$02 Decrease the entry counter by one and loop back to #R$8AFD until it
. is zero.
N $8B1B Leave the table on the screen until "fire" is pressed.
  $8B1B,$05 Call #R$8055 with a count of #N$64.
  $8B20,$03 Call #R$8479.
N $8B23 Keep the map and the sound going while waiting for the player.
@ $8B23 label=Display_HighScoreTable_WaitForFire_Loop
  $8B23,$05 Call #R$8055 with a count of #N$01.
  $8B28,$03 Call #R$85E7.
  $8B2B,$05 Jump back to #R$8B23 until "fire" is pressed.
  $8B30,$01 Return.

t $8B31 Messaging: Menu
@ $8B31 label=Messaging_SelectControls
D $8B31 Printed by #R$83AA.
N $8B31 The options for choosing a game; see #R$83AA.
  $8B31,$0F,$0E:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(select-01)
@ $8B40 label=Messaging_UserDefinedKeys
  $8B40,$13,$12:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(select-02)
@ $8B53 label=Messaging_KempstonJoystick
  $8B53,$13,$12:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(select-03)
@ $8B66 label=Messaging_Interface2
  $8B66,$0D,$0C:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(select-04)
@ $8B73 label=Messaging_CursorKeys
  $8B73,$15,$14:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(select-05)

t $8B88 Messaging: Redefine Keys
@ $8B88 label=Messaging_PleaseSelectKeys
D $8B88 Printed by #R$83AA, when the player chooses their own keys.
N $8B88 The prompts for redefining the keys; see #R$83AA.
  $8B88,$0E,$0D:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(redefine-keys-01)
@ $8B96 label=Messaging_RedefineKeys_Right
  $8B96,$09,$08:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(redefine-keys-02)
@ $8B9F label=Messaging_RedefineKeys_Down
  $8B9F,$09,$08:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(redefine-keys-03)
@ $8BA8 label=Messaging_RedefineKeys_Left
  $8BA8,$09,$08:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(redefine-keys-04)
@ $8BB1 label=Messaging_RedefineKeys_Up
  $8BB1,$09,$08:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(redefine-keys-05)
@ $8BBA label=Messaging_RedefineKeys_Fire
  $8BBA,$09,$08:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(redefine-keys-06)

t $8BC3 Messaging: Visa Application
@ $8BC3 label=Messaging_VisaApplication
D $8BC3 Printed by #R$84D5 and #R$8548.
N $8BC3 The first visa application; see #R$84D5.
  $8BC3,$10,$0F:$01
. #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(visa-application-01)
@ $8BD3 label=Messaging_FormNo
  $8BD3,$15,$14:$01
. #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(visa-application-02)
N $8BE8 The prompt for the player's name; see #R$8548.
@ $8BE8 label=Messaging_Name
  $8BE8,$16,$15:$01
. #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(visa-application-03)
N $8BFE Asks if there is a second player; see #R$84D5.
@ $8BFE label=Messaging_AnotherForm
  $8BFE,$12,$11:$01
. #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(visa-application-04)

t $8C10 Messaging: No
@ $8C10 label=Messaging_No
D $8C10 Printed by #R$8519. It is also the first word of the message which
. #R$8749 prints when the player can't afford a flight.
  $8C10,$03,$02:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(no)

t $8C13 Messaging: Discounts
@ $8C13 label=Messaging_Discounts
D $8C13 Printed by #R$8749 after #R$8C10, when the player can't afford a flight.
  $8C13,$09,$08:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(discounts)

t $8C1C Messaging: Allowed
@ $8C1C label=Messaging_Allowed
D $8C1C Printed by #R$8749 after #R$8C13, when the player can't afford a flight.
  $8C1C,$07,$06:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(allowed)

t $8C23 Messaging: Yes
@ $8C23 label=Messaging_Yes
D $8C23 Printed by #R$8519.
  $8C23,$03,$02:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(yes)

t $8C26 Messaging: Pound Symbol
@ $8C26 label=Messaging_PoundSymbol
D $8C26 Printed by #R$8600 and #R$8666, in front of an amount of cash.
  $8C26,$01 #FONT$F840,attr=$4E,chars=$00(`)(pound)

t $8C27 Messaging: Arrow Symbol
@ $8C27 label=Messaging_Arrow
D $8C27 Printed by #R$8830.
  $8C27,$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(arrow)

t $8C28 1UP/ 2UP Player Details
@ $8C28 label=1UP_Name
D $8C28 The details of both players. *#R$EFF2 points to the one whose turn it
. is.
N $8C28 1UP variables.
  $8C28,$08,$07:$01 1UP Player name:
. #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(1up-name).
@ $8C30 label=1UP_Location
W $8C30,$02 1UP Location pointer.
@ $8C32 label=1UP_Score
B $8C32,$03 1UP Score.
N $8C35 See #POKE(9999,£9999).
@ $8C35 label=1UP_Cash
B $8C35,$02 1UP Cash.
@ $8C37 label=1UP_State
B $8C37,$01 1UP State.
N $8C38 2UP variables.
@ $8C38 label=2UP_Name
  $8C38,$08,$07:$01 2UP Player name:
. #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(2up-name).
@ $8C40 label=2UP_Location
W $8C40,$02 2UP Location pointer.
@ $8C42 label=2UP_Score
B $8C42,$03 2UP Score.
@ $8C45 label=2UP_Cash
B $8C45,$02 2UP Cash.
@ $8C47 label=2UP_State
B $8C47,$01 2UP State.

t $8C48 Messaging: Header
@ $8C48 label=Messaging_Header
D $8C48 Printed by #R$8600.
  $8C48,$1E,$1D:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(header)

t $8C66 Messaging: In
@ $8C66 label=Messaging_In
D $8C66 Printed by #R$8600, before the name of the location.
  $8C66,$02,$01:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(in)

t $8C68 Messaging: Travel Header
@ $8C68 label=Messaging_TravelHeader
D $8C68 Printed by #R$8666, above the list of destinations.
  $8C68,$12,$11:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(travel-header)

t $8C7A Messaging: Job Complete
@ $8C7A label=Messaging_JobComplete
D $8C7A Printed by #R$8666, if the job at this location has been done.
  $8C7A,$0D,$0C:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(job-complete)

t $8C87 Messaging: Accept Job Offered
@ $8C87 label=Messaging_AcceptJobOffered
D $8C87 Printed by #R$8666, if the job at this location hasn't been done.
  $8C87,$12,$11:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(accept-job)

t $8C99 Messaging: Stop Press
@ $8C99 label=Messaging_StopPress
D $8C99 The start of every ticker message; see #R$835F.
  $8C99,$21,$20:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(stop-press)

t $8CBA Messaging: Flies To
@ $8CBA label=Messaging_FliesTo
D $8CBA Added to the ticker by #R$823B, when the player flies to a new
. destination.
  $8CBA,$09,$08:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(flies-to)

t $8CC3 Messaging: Stranded In
@ $8CC3 label=Messaging_StrandedIn
D $8CC3 Added to the ticker by #R$823B, when the player can't leave the
. location.
  $8CC3,$0D,$0C:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(stranded-in)

t $8CD0 Messaging: Penniless
@ $8CD0 label=Messaging_Penniless
D $8CD0 Added to the ticker by #R$823B after the name of the location, when the
. player has run out of money.
  $8CD0,$0C,$0B:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(penniless)

t $8CDC Messaging: Without Fare Home
@ $8CDC label=Messaging_WithoutFareHome
D $8CDC Added to the ticker by #R$823B after the name of the location, when the
. player can't afford to fly.
  $8CDC,$14,$13:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(without-fare-home)

t $8CF0 Messaging: Deported Russia
@ $8CF0 label=Messaging_DeportedRussia
D $8CF0 Added to the ticker by #R$823B, when the player is deported from Moscow.
  $8CF0,$27,$26:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(deported-russia)

t $8D17 Messaging: Denies Smuggling
@ $8D17 label=Messaging_DeniesSmuggling
D $8D17 Added to the ticker by #R$823B after #R$8CF0, if the player has any
. bonus points.
  $8D17,$19,$18:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(denies-smuggling)

t $8D30 Messaging: Killed In Spain
@ $8D30 label=Messaging_KilledInSpain
D $8D30 Added to the ticker by #R$823B, when the player is hit by the bull in
. Madrid.
  $8D30,$25,$24:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(killed-in-spain)

t $8D55 Messaging: His
@ $8D55 label=Messaging_His
D $8D55 Added to the ticker by #R$823B after #R$8D30, if the player has any
. bonus points.
  $8D55,$05,$04:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(his)

t $8D5A Messaging: Flown Back To UK
@ $8D5A label=Messaging_FlownBackToUK
D $8D5A Added to the ticker by #R$823B after the bonus points, when the player
. is hit by the bull in Madrid.
  $8D5A,$31,$30:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(flown-back-to-uk)

t $8D8B Messaging: Successful Clean Up
@ $8D8B label=Messaging_SuccessfulCleanUp
D $8D8B Added to the ticker by #R$823B, before the name of the location.
  $8D8B,$18,$17:$01
. #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(successful-clean-up)

t $8DA3 Messaging: Full Stop
@ $8DA3 label=Messaging_FullStop
D $8DA3 Added to the ticker by #R$823B after the name of the location, if there
. are no bonus points to mention.
  $8DA3,$02,$01:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(full-stop)

t $8DA5 Messaging: And Gains
@ $8DA5 label=Messaging_AndGains
D $8DA5 Added to the ticker by #R$823B after the name of the location, if the
. player has any bonus points.
  $8DA5,$0C,$0B:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(and-gains)

t $8DB1 Messaging: Bonus Pts
@ $8DB1 label=Messaging_BonusPts
D $8DB1 Added to the ticker by #R$823B, after the number of bonus points.
  $8DB1,$0B,$0A:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(bonus-pts)

t $8DBC Messaging: Game Complete
@ $8DBC label=Messaging_GameComplete
D $8DBC Added to the ticker by #R$823B, when the player has completed every
. location.
  $8DBC,$3D,$3C:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(game-complete)

t $8DF9 Messaging: Famous Trashmen
@ $8DF9 label=Messaging_FamousTrashmen
D $8DF9 Printed by #R$8A84, above the high scores.
  $8DF9,$0F,$0E:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(famous-trashmen)

t $8E08 Messaging: High Scores
@ $8E08 label=Messaging_HighScores
D $8E08 The four highest scores, starting with the best. The names are blank
. until somebody is added by #R$8A84.
N $8E08 High score position: #N$01.
  $8E08,$08,$07:$01 Name:
. #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(high-score-1).
B $8E10,$03 Score.
N $8E13 High score position: #N$02.
  $8E13,$08,$07:$01 Name:
. #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(high-score-2).
B $8E1B,$03 Score.
N $8E1E High score position: #N$03.
  $8E1E,$08,$07:$01 Name:
. #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(high-score-3).
B $8E26,$03 Score.
N $8E29 High score position: #N$04.
  $8E29,$08,$07:$01 Name:
. #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(high-score-4).
B $8E31,$03 Score.

t $8E34 Messaging: Change Controls
@ $8E34 label=Messaging_ChangeControls
D $8E34 Printed by #R$883C, at the end of the game.
  $8E34,$11,$10:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(change-controls)

t $8E45 Messaging: Change Players
@ $8E45 label=Messaging_ChangePlayers
D $8E45 Printed by #R$883C, at the end of the game.
  $8E45,$10,$0F:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(change-players)

b $8E55 Key Map: Kempston Joystick
@ $8E55 label=KeyMap_Kempston
D $8E55 Copied to #R$EFE0 by #R$83AA, if this is chosen from the menu.
N $8E55 Right.
N $8E58 Down.
N $8E5B Left.
N $8E5E Up.
N $8E61 Fire.
W $8E55,$02 Port.
  $8E57,$01 The bit for this control.
L $8E55,$03,$05,$02

b $8E64 Key Map: Interface 2 Joystick
@ $8E64 label=KeyMap_Interface2
D $8E64 Copied to #R$EFE0 by #R$83AA, if this is chosen from the menu.
N $8E64 Right.
N $8E67 Down.
N $8E6A Left.
N $8E6D Up.
N $8E70 Fire.
W $8E64,$02 Port.
  $8E66,$01 The bit for this control.
L $8E64,$03,$05,$02

b $8E73 Key Map: Cursor Keys
@ $8E73 label=KeyMap_CursorKeys
D $8E73 Copied to #R$EFE0 by #R$83AA, if this is chosen from the menu.
N $8E73 Right.
N $8E76 Down.
N $8E79 Left.
N $8E7C Up.
N $8E7F Fire.
W $8E73,$02 Port.
  $8E75,$01 The bit for this control.
L $8E73,$03,$05,$02

b $8E82 Table: Locations
@ $8E82 label=London_Location
D $8E82 Every location in the game, with the places which can be reached from it
. and what each flight costs.
N $8E82 Location #N$01: London (not a "real" location).
W $8E82,$02 Data: #N((#PEEK(#PC+$01)*$0100)+#PEEK(#PC),$04,$04) (not a level).
@ $8E84 label=London_MapCoordinates
  $8E84,$02 Map co-ordinates.
@ $8E86 label=London_Destinations_First
W $8E86,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8E88,$02 Cost: "#MONEY".
@ $8E8A label=London_Destinations_Second
W $8E8A,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8E8C,$02 Cost: "#MONEY".
@ $8E8E label=London_Destinations_Third
W $8E8E,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8E90,$02 Cost: "#MONEY".
@ $8E92 label=London_State
  $8E92,$01 State: #STATE(#PEEK(#PC)).
@ $8E93 label=London_Name
T $8E93,$07,$06:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(location-london)
N $8E9A Location #N$02: Madrid.
@ $8E9A label=Madrid_Location
W $8E9A,$02 Data: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
@ $8E9C label=Madrid_MapCoordinates
  $8E9C,$02 Map co-ordinates.
@ $8E9E label=Madrid_Destinations_First
W $8E9E,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8EA0,$02 Cost: "#MONEY".
@ $8EA2 label=Madrid_Destinations_Second
W $8EA2,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8EA4,$02 Cost: "#MONEY".
@ $8EA6 label=Madrid_Destinations_Third
W $8EA6,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8EA8,$02 Cost: "#MONEY".
@ $8EAA label=Madrid_State
  $8EAA,$01 State: #STATE(#PEEK(#PC)).
@ $8EAB label=Madrid_Name
T $8EAB,$07,$06:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(location-madrid)
N $8EB2 Location #N$03: Paris.
@ $8EB2 label=Paris_Location
W $8EB2,$02 Data: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
@ $8EB4 label=Paris_MapCoordinates
  $8EB4,$02 Map co-ordinates.
@ $8EB6 label=Paris_Destinations_First
W $8EB6,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8EB8,$02 Cost: "#MONEY".
@ $8EBA label=Paris_Destinations_Second
W $8EBA,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8EBC,$02 Cost: "#MONEY".
@ $8EBE label=Paris_Destinations_Third
W $8EBE,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8EC0,$02 Cost: "#MONEY".
@ $8EC2 label=Paris_State
  $8EC2,$01 State: #STATE(#PEEK(#PC)).
@ $8EC3 label=Paris_Name
T $8EC3,$06,$05:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(location-paris)
N $8EC9 Location #N$04: Munich.
@ $8EC9 label=Munich_Location
W $8EC9,$02 Data: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
@ $8ECB label=Munich_MapCoordinates
  $8ECB,$02 Map co-ordinates.
@ $8ECD label=Munich_Destinations_First
W $8ECD,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8ECF,$02 Cost: "#MONEY".
@ $8ED1 label=Munich_Destinations_Second
W $8ED1,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8ED3,$02 Cost: "#MONEY".
@ $8ED5 label=Munich_Destinations_Third
W $8ED5,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8ED7,$02 Cost: "#MONEY".
@ $8ED9 label=Munich_State
  $8ED9,$01 State: #STATE(#PEEK(#PC)).
@ $8EDA label=Munich_Name
T $8EDA,$07,$06:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(location-munich)
N $8EE1 Location #N$05: Moscow.
@ $8EE1 label=Moscow_Location
W $8EE1,$02 Data: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
@ $8EE3 label=Moscow_MapCoordinates
  $8EE3,$02 Map co-ordinates.
@ $8EE5 label=Moscow_Destinations_First
W $8EE5,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8EE7,$02 Cost: "#MONEY".
@ $8EE9 label=Moscow_Destinations_Second
W $8EE9,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8EEB,$02 Cost: "#MONEY".
@ $8EED label=Moscow_Destinations_Third
W $8EED,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8EEF,$02 Cost: "#MONEY".
@ $8EF1 label=Moscow_State
  $8EF1,$01 State: #STATE(#PEEK(#PC)).
@ $8EF2 label=Moscow_Name
T $8EF2,$07,$06:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(location-moscow)
N $8EF9 Location #N$06: Jerusalem.
@ $8EF9 label=Jerusalem_Location
W $8EF9,$02 Data: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
@ $8EFB label=Jerusalem_MapCoordinates
  $8EFB,$02 Map co-ordinates.
@ $8EFD label=Jerusalem_Destinations_First
W $8EFD,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8EFF,$02 Cost: "#MONEY".
@ $8F01 label=Jerusalem_Destinations_Second
W $8F01,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8F03,$02 Cost: "#MONEY".
@ $8F05 label=Jerusalem_Destinations_Third
W $8F05,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8F07,$02 Cost: "#MONEY".
@ $8F09 label=Jerusalem_State
  $8F09,$01 State: #STATE(#PEEK(#PC)).
@ $8F0A label=Jerusalem_Name
T $8F0A,$0A,$09:$01
. #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(location-jerusalem)
N $8F14 Location #N$07: Benares.
@ $8F14 label=Benares_Location
W $8F14,$02 Data: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
@ $8F16 label=Benares_MapCoordinates
  $8F16,$02 Map co-ordinates.
@ $8F18 label=Benares_Destinations_First
W $8F18,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8F1A,$02 Cost: "#MONEY".
@ $8F1C label=Benares_Destinations_Second
W $8F1C,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8F1E,$02 Cost: "#MONEY".
@ $8F20 label=Benares_Destinations_Third
W $8F20,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8F22,$02 Cost: "#MONEY".
@ $8F24 label=Benares_State
  $8F24,$01 State: #STATE(#PEEK(#PC)).
@ $8F25 label=Benares_Name
T $8F25,$08,$07:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(location-benares)
N $8F2D Location #N$08: Hong Kong.
@ $8F2D label=HongKong_Location
W $8F2D,$02 Data: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
@ $8F2F label=HongKong_MapCoordinates
  $8F2F,$02 Map co-ordinates.
@ $8F31 label=HongKong_Destinations_First
W $8F31,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8F33,$02 Cost: "#MONEY".
@ $8F35 label=HongKong_Destinations_Second
W $8F35,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8F37,$02 Cost: "#MONEY".
@ $8F39 label=HongKong_Destinations_Third
W $8F39,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8F3B,$02 Cost: "#MONEY".
@ $8F3D label=HongKong_State
  $8F3D,$01 State: #STATE(#PEEK(#PC)).
@ $8F3E label=HongKong_Name
T $8F3E,$0A,$09:$01
. #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(location-hong-kong)
N $8F48 Location #N$09: Alice Springs.
@ $8F48 label=AliceSprings_Location
W $8F48,$02 Data: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
@ $8F4A label=AliceSprings_MapCoordinates
  $8F4A,$02 Map co-ordinates.
@ $8F4C label=AliceSprings_Destinations_First
W $8F4C,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8F4E,$02 Cost: "#MONEY".
@ $8F50 label=AliceSprings_Destinations_Second
W $8F50,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8F52,$02 Cost: "#MONEY".
@ $8F54 label=AliceSprings_Destinations_Third
W $8F54,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8F56,$02 Cost: "#MONEY".
@ $8F58 label=AliceSprings_State
  $8F58,$01 State: #STATE(#PEEK(#PC)).
@ $8F59 label=AliceSprings_Name
T $8F59,$0E,$0D:$01
. #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(location-alice-springs)
N $8F67 Location #N$0A: Samoa.
@ $8F67 label=Samoa_Location
W $8F67,$02 Data: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
@ $8F69 label=Samoa_MapCoordinates
  $8F69,$02 Map co-ordinates.
@ $8F6B label=Samoa_Destinations_First
W $8F6B,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8F6D,$02 Cost: "#MONEY".
@ $8F6F label=Samoa_Destinations_Second
W $8F6F,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8F71,$02 Cost: "#MONEY".
@ $8F73 label=Samoa_Destinations_Third
W $8F73,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8F75,$02 Cost: "#MONEY".
@ $8F77 label=Samoa_State
  $8F77,$01 State: #STATE(#PEEK(#PC)).
@ $8F78 label=Samoa_Name
T $8F78,$06,$05:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(location-samoa)
N $8F7E Location #N$0B: Chichen Itza.
@ $8F7E label=ChichenItza_Location
W $8F7E,$02 Data: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
@ $8F80 label=ChichenItza_MapCoordinates
  $8F80,$02 Map co-ordinates.
@ $8F82 label=ChichenItza_Destinations_First
W $8F82,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8F84,$02 Cost: "#MONEY".
@ $8F86 label=ChichenItza_Destinations_Second
W $8F86,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8F88,$02 Cost: "#MONEY".
@ $8F8A label=ChichenItza_Destinations_Third
W $8F8A,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8F8C,$02 Cost: "#MONEY".
@ $8F8E label=ChichenItza_State
  $8F8E,$01 State: #STATE(#PEEK(#PC)).
@ $8F8F label=ChichenItza_Name
T $8F8F,$0D,$0C:$01
. #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(location-chichen-itza)
N $8F9C Location #N$0C: New Orleans.
@ $8F9C label=NewOrleans_Location
W $8F9C,$02 Data: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
@ $8F9E label=NewOrleans_MapCoordinates
  $8F9E,$02 Map co-ordinates.
@ $8FA0 label=NewOrleans_Destinations_First
W $8FA0,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8FA2,$02 Cost: "#MONEY".
@ $8FA4 label=NewOrleans_Destinations_Second
W $8FA4,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8FA6,$02 Cost: "#MONEY".
@ $8FA8 label=NewOrleans_Destinations_Third
W $8FA8,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8FAA,$02 Cost: "#MONEY".
@ $8FAC label=NewOrleans_State
  $8FAC,$01 State: #STATE(#PEEK(#PC)).
@ $8FAD label=NewOrleans_Name
T $8FAD,$0C,$0B:$01
. #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(location-new-orleans)
N $8FB9 Location #N$0D: Kanyu.
@ $8FB9 label=Kanyu_Location
W $8FB9,$02 Data: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
@ $8FBB label=Kanyu_MapCoordinates
  $8FBB,$02 Map co-ordinates.
@ $8FBD label=Kanyu_Destinations_First
W $8FBD,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8FBF,$02 Cost: "#MONEY".
@ $8FC1 label=Kanyu_Destinations_Second
W $8FC1,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8FC3,$02 Cost: "#MONEY".
@ $8FC5 label=Kanyu_Destinations_Third
W $8FC5,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8FC7,$02 Cost: "#MONEY".
@ $8FC9 label=Kanyu_State
  $8FC9,$01 State: #STATE(#PEEK(#PC)).
@ $8FCA label=Kanyu_Name
T $8FCA,$06,$05:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(location-kanyu)
N $8FD0 Location #N$0E: Sao Paulo.
@ $8FD0 label=SaoPaulo_Location
W $8FD0,$02 Data: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
@ $8FD2 label=SaoPaulo_MapCoordinates
  $8FD2,$02 Map co-ordinates.
@ $8FD4 label=SaoPaulo_Destinations_First
W $8FD4,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8FD6,$02 Cost: "#MONEY".
@ $8FD8 label=SaoPaulo_Destinations_Second
W $8FD8,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8FDA,$02 Cost: "#MONEY".
@ $8FDC label=SaoPaulo_Destinations_Third
W $8FDC,$02 Location: #R((#PEEK(#PC+$01)*$0100)+#PEEK(#PC)).
  $8FDE,$02 Cost: "#MONEY".
@ $8FE0 label=SaoPaulo_State
  $8FE0,$01 State: #STATE(#PEEK(#PC)).
@ $8FE1 label=SaoPaulo_Name
T $8FE1,$0A,$09:$01
. #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(location-sao-paulo)

b $8FEB Tune Data
@ $8FEB label=Tune_Data
D $8FEB Each note is a pitch, where a lower number is a higher note, followed by
. a duration in frames. See #R$8079.
  $8FEB,$66,$02
  $9051,$01 Terminator.

c $9052 Initialise Sub-Game
@ $9052 label=Initialise_SubGame
D $9052 Draws the playarea for the current location, then sets up its sub-game
. and plays it.
  $9052,$03 Call #R$908B.
  $9055,$03 Call #R$9126.
  $9058,$03 Call #R$90A2.
  $905B,$03 Call #R$90FC.
  $905E,$03 Call #R$9194.
  $9061,$06 Write *#R$99D1 to *#R$92BD(#N$92BE).
  $9067,$06 Write *#R$99D5 to *#R$7204.
  $906D,$06 Write #R$9A32 to *#R$99BA.
  $9073,$06 Write #R$99F0 to *#R$99A7.
N $9079 #HTML(Self-modifying code; this alters the <code>CALL</code> below.)
  $9079,$09 Call the routine pointed to by *#R$99D3.
  $9082,$03 Call #R$9134.
  $9085,$03 Call #R$9163.
  $9088,$03 Jump to #R$9270.

c $908B Copy Sub-Game Data
@ $908B label=Copy_SubGameData
D $908B Copies the data for the current location's sub-game to #R$99C4, where
. the rest of the routines expect to find it.
  $908B,$04 Point #REGix at the active player's data, using *#R$EFF2.
  $908F,$06 Fetch the player's current location and store it in #REGhl.
  $9095,$04 Store a pointer to the current location's game data in #REGhl.
  $9099,$08 Copy #N($002F,$04,$04) bytes from *#REGhl to *#R$99C4.
  $90A1,$01 Return.

c $90A2 Build Playarea Tiles
@ $90A2 label=Build_PlayareaTiles
D $90A2 Unpacks the location's tile map into the playarea cells. In each byte
. of the map, the upper four bits are the repeat count and the lower four bits
. are the tile number.
  $90A2,$04 Point #REGix at the first playarea cell in #R$6240.
  $90A6,$03 Point #REGhl at the tile map, using *#R$99C4.
N $90A9 Unpack one byte of the map at a time.
@ $90A9 label=Build_PlayareaTiles_Loop
  $90A9,$01 Fetch a byte of the tile map.
  $90AA,$04 Jump to #R$90CA if this is the terminator.
M $90AE,$0E Split the byte in two: the repeat count goes into #REGb and the tile
. number, multiplied by #N$08 to give an offset, stays in #REGa.
  $90AE,$09
  $90B7,$02,b$01 Keep only bits 0-3.
  $90B9,$03
  $90BC,$01 Stash the tile map pointer on the stack.
N $90BD Write the same tile to as many cells as the repeat count.
@ $90BD label=Build_PlayareaTiles_Repeat
  $90BD,$02 Stash the repeat count and the tile offset on the stack.
  $90BF,$03 Call #R$90E8.
  $90C2,$02 Restore the tile offset and the repeat count from the stack.
  $90C4,$02 Decrease the repeat count by one and loop back to #R$90BD until it
. is zero.
  $90C6,$01 Restore the tile map pointer from the stack.
  $90C7,$01 Move to the next byte of the tile map.
  $90C8,$02 Jump to #R$90A9.
N $90CA The tiles are done, so point every entry of the cell pointer table at
. its own background cell.
@ $90CA label=Build_CellPointers
  $90CA,$04 Point #REGix at the cell pointer table (#R$7800).
  $90CE,$03 Point #REGhl at the first cell (#R$6000).
  $90D1,$03 Set a counter in #REGbc of #N$0300 cells.
  $90D4,$03 Each cell is #N($0006,$04,$04) bytes long.
N $90D7 The background is the only thing in each cell so far.
@ $90D7 label=Build_CellPointers_Loop
  $90D7,$06 Write the cell address to the table (high byte first).
  $90DD,$04 Move to the next table entry.
  $90E1,$01 Move to the next cell.
  $90E2,$05 Decrease the cell counter by one and loop back to #R$90D7 until it
. is zero.
  $90E7,$01 Return.
N $90E8 Write the tile graphic address to one cell. #REGa holds the tile offset,
. and #REGix points to the cell.
@ $90E8 label=Build_PlayareaTile
  $90E8,$08 Add the tile offset to *#R$99C6 (its low byte is in #REGa).
N $90F0 The low byte of the address is in #REGa, and #REGd has any carry added.
@ $90F0 label=Build_PlayareaTile_Write
  $90F0,$06 Write the tile graphic address to the cell.
  $90F6,$05 Move to the next cell.
  $90FB,$01 Return.

c $90FC Build Playarea Attributes
@ $90FC label=Build_PlayareaAttributes
D $90FC Unpacks the location's attribute map into the playarea cells. In each
. byte of the map, the upper four bits are the repeat count and the lower four
. bits are an index into the location's palette.
  $90FC,$03 Point #REGhl at the attribute map, using *#R$99C8.
  $90FF,$04 Point #REGix at the first playarea cell in #R$6240.
N $9103 The three nibble rotations leave the attribute map unchanged.
@ $9103 label=Build_PlayareaAttributes_Loop
  $9103,$02 Start with #N$00 for the nibble rotations.
  $9105,$02 Fetch the repeat count from the upper four bits of *#REGhl.
  $9107,$01 Return if this is the terminator.
  $9108,$01 Store the repeat count in #REGb.
  $9109,$02 Fetch the palette index from *#REGhl.
  $910B,$01 Store the palette index in #REGc.
  $910C,$02 Finish restoring *#REGhl.
  $910E,$04 Point #REGde at the palette, using *#R$99CA.
  $9112,$05 Add the palette index, carrying into the high byte if needed.
N $9117 The palette pointer is ready, so look up the colour.
@ $9117 label=Build_PlayareaAttributes_Fetch
  $9117,$02 Fetch the attribute byte from the palette.
  $9119,$03 Each cell is #N($0006,$04,$04) bytes long.
N $911C Write the same attribute to as many cells as the repeat count.
@ $911C label=Build_PlayareaAttributes_Repeat
  $911C,$03 Write the attribute byte to the cell.
  $911F,$02 Move to the next cell.
  $9121,$02 Decrease the repeat count by one and loop back to #R$911C until it
. is zero.
  $9123,$01 Move to the next byte of the attribute map.
  $9124,$02 Jump to #R$9103.

c $9126 Clear Shadow Buffer
@ $9126 label=Clear_ShadowBuffer
D $9126 Empties the shadow buffer, ready for the cells of the next sub-game.
  $9126,$0D Write #N$00 to #N($2000,$04,$04) bytes starting from #R$6000.
  $9133,$01 Return.

c $9134 Copy Buffer To Screen
@ $9134 label=Copy_BufferToScreen
D $9134 Draws every cell in the playarea.
  $9134,$03 Set the size of the playarea in #REGbc (width #N($20), height
. #N$12).
  $9137,$03 Point #REGhl at the playarea cell pointers: #R$78C0.
N $913A Draw one row of the playarea at a time, from left to right.
@ $913A label=Copy_BufferToScreen_Loop
  $913A,$02 Stash the playarea size and the cell position on the stack.
  $913C,$03 Call #R$9562.
  $913F,$01 Restore the cell position from the stack.
  $9140,$02 Move to the next cell position.
  $9142,$01 Restore the playarea size from the stack.
  $9143,$02 Decrease the playarea width counter by one and loop back to #R$913A
. until the whole width has been drawn for this line.
  $9145,$02 Reset the playarea width in #REGb back to #N$20.
  $9147,$01 Decrease the playarea height counter by one.
  $9148,$02 Jump to #R$913A until all the playarea lines have been drawn.
  $914A,$03 Point #REGhl at the line above the playarea: #N$4040 (screen
. buffer).
  $914D,$02 Set a counter in #REGc for #N$20 characters.
  $914F,$03 Call #R$8A76.
  $9152,$03 Point #REGhl at the lines below the playarea: #N$50A0 (screen
. buffer).
  $9155,$02 Set a counter in #REGc for #N$60 characters.
  $9157,$03 Jump to #R$8A76.

c $915A Copy UDG To Screen
@ $915A label=Copy_UDGToScreen
D $915A Copies the eight bytes of a graphic to one character square on the
. screen.
R $915A DE Destination screen buffer address
R $915A HL Source UDG address
  $915A,$02 Set a counter in #REGb for the #N$08 lines of the UDG.
N $915C The pixel lines of a character square are #N$0100 bytes apart on the
. screen.
@ $915C label=Copy_UDGToScreen_Loop
  $915C,$02 Copy a line of the UDG to the screen.
  $915E,$01 Move to the next line of the UDG.
  $915F,$01 Move down one pixel line on the screen.
  $9160,$02 Decrease counter by one and loop back to #R$915C until counter is
. zero.
  $9162,$01 Return.

c $9163 Paint Header And Footer
@ $9163 label=Paint_HeaderAndFooter
D $9163 Colours everything around the playarea, and sets the border to match.
  $9163,$03 Fetch the header and footer attribute from *#R$99CC.
  $9166,$01 Stash this value temporarily in #REGc.
  $9167,$02,b$01 Keep only bits 3-5.
  $9169,$03 Move the PAPER colour down to bits 0-2, to use it for the border.
  $916C,$02 Set border to the colour held by #REGa.
  $916E,$03 Write #REGa to *#R$99CC.
  $9171,$01 Restore the original value of #REGa.
  $9172,$03 Point #REGhl at the header: #N$5800 (attribute buffer).
  $9175,$03 Call #R$918D.
  $9178,$03 Point #REGhl at the footer: #N$5AA0 (attribute buffer).
  $917B,$03 Call #R$918D.
  $917E,$02 Set a counter in #REGb for the playarea height: #N$12.
  $9180,$03 The rightmost column is #N($001F,$04,$04) cells after the leftmost.
  $9183,$03 Point #REGhl at the first playarea row: #N$5860 (attribute buffer).
N $9186 The header and footer are done, so only the edges of the playarea are
. left.
@ $9186 label=Paint_PlayareaEdges_Loop
  $9186,$01 Write the attribute to the leftmost column of this row.
  $9187,$01 Move to the rightmost column.
  $9188,$01 Write the attribute to the rightmost column.
  $9189,$01 Move to the start of the next row.
  $918A,$02 Decrease counter by one and loop back to #R$9186 until counter is
. zero.
  $918C,$01 Return.

c $918D Handler: Paint Header And Footer
@ $918D label=Handler_PaintHeaderAndFooter
D $918D Colours three whole lines of the screen.
R $918D A Attribute value to write
R $918D HL Attribute buffer address
  $918D,$02 Set a counter in #REGb for #N$03 whole lines.
N $918F Colour one cell at a time.
@ $918F label=Handler_PaintHeaderAndFooter_Loop
  $918F,$01 Write the attribute byte to *#REGhl.
  $9190,$01 Move to the next cell.
  $9191,$02 Decrease the counter by one and loop back to #R$918F until the
. counter is zero.
  $9193,$01 Return.

c $9194 Build Playarea Collisions
@ $9194 label=Build_PlayareaCollisions
D $9194 Unpacks the location's collision map into the playarea cells. In each
. byte of the map, bits 2-7 are the repeat count, bit 1 is set for scenery which
. can hide a sprite and bit 0 is set for scenery which is solid.
  $9194,$03 Each cell is #N($0006,$04,$04) bytes long.
  $9197,$03 Point #REGhl at the collision map, using *#R$99CD.
  $919A,$04 Point #REGix at the first playarea cell in #R$6240.
N $919E Unpack one byte of the map at a time.
@ $919E label=Build_PlayareaCollisions_Loop
  $919E,$01 Fetch a byte of the collision map.
  $919F,$05 Store the repeat count in #REGb.
  $91A4,$02 Jump to #R$91B6 if this is the terminator.
  $91A6,$02,b$01 Keep only bits 0-1.
  $91A8,$03 Move bit 1 into #REGc, and bit 0 into the carry flag.
  $91AB,$01 Copy bit 0 into both of the lowest bits of #REGa.
  $91AC,$02,b$01 Keep only bits 0-1 (solid to Trashman, and to everyone else).
  $91AE,$02,b$01 Set bit 2, so that the cell will be drawn.
  $91B0,$03 Call #R$921B.
  $91B3,$01 Move to the next byte of the collision map.
  $91B4,$02 Jump to #R$919E.
N $91B6 Make the rows above and below the playarea solid to Trashman, and hide
. any part of a sprite which overlaps them.
@ $91B6 label=Build_PlayareaEdges
  $91B6,$04 Point #REGix at the first row of cells (#R$6000).
  $91BA,$02 Use the highest priority, #N$07.
  $91BC,$02 Set only the "solid to Trashman" flag.
  $91BE,$02 Set a counter in #REGb for three rows of cells.
  $91C0,$03 Call #R$921B.
  $91C3,$04 Point #REGix at the first row below the playarea (#R$6FC0).
  $91C7,$02 Set a counter in #REGb for three rows of cells.
  $91C9,$03 Call #R$921B.
N $91CC Do the same for the leftmost and rightmost columns of the playarea.
  $91CC,$02 Set a counter in #REGb for the playarea height: #N$12.
  $91CE,$04 Point #REGix at the first playarea cell in #R$6240.
  $91D2,$03 Set #REGde to #N($00C0,$04,$04), the length of one row of cells.
N $91D5 Both ends of the row get the same treatment.
@ $91D5 label=Build_PlayareaEdges_Loop
  $91D5,$08 Set the flags and the priority of the leftmost cell.
  $91DD,$02 Move to the next row.
  $91DF,$08 Set the flags and the priority of the rightmost cell of the row
. above.
  $91E7,$02 Decrease the row counter by one and loop back to #R$91D5 until all
. of the rows are done.
N $91E9 Work out how the scenery hides the sprites. Going up each column, the
. priority of the scenery goes up by one for every cell from its base. The cells
. of a character also have higher priorities from the feet to the head, so this
. decides if the character is in front of the scenery or behind it.
  $91E9,$04 Point #REGix at the last playarea row, column #N$01.
  $91ED,$03 Set counters for the rows (#REGb=#N$12) and the columns
. (#REGc=#N$1E).
  $91F0,$03 Set #REGde to minus #N($00C0,$04,$04), to move up one row of cells.
N $91F3 Work up each column in turn, starting from the bottom.
@ $91F3 label=Build_Priorities_Column
  $91F3,$03 Stash the counters and the column pointer on the stack.
  $91F6,$02 Start with a priority of #N($06), as the scenery at the bottom has
. its base off the playarea.
N $91F8 The priority rises by one for each cell of scenery on the way up, and
. goes back to zero where there isn't any.
@ $91F8 label=Build_Priorities_Loop
  $91F8,$06 Jump to #R$9213 if this scenery can hide a sprite.
  $91FE,$02 Reset the priority to #N$00.
N $9200 The priority for this cell is now in #REGa.
@ $9200 label=Build_Priorities_Write
  $9200,$03 Write the priority to the cell.
  $9203,$02 Move up one row.
  $9205,$02 Decrease the row counter by one and loop back to #R$91F8 until the
. column is done.
  $9207,$02 Restore the column pointer from the stack.
  $9209,$05 Move to the next column.
  $920E,$01 Restore the counters from the stack.
  $920F,$01 Decrease the column counter by one.
  $9210,$02 Jump to #R$91F3 until all of the columns are done.
  $9212,$01 Return.
N $9213 Increase the priority, up to a maximum of #N$06.
@ $9213 label=Build_Priorities_Increase
  $9213,$04 Jump to #R$9200 if the priority is already #N$06.
  $9217,$02 Increase the priority by one.
  $9219,$02 Jump to #R$9200.
N $921B Write the same flags and priority to a run of cells. #REGix points to
. the first cell, #REGb holds the number of cells and #REGde is the length of
. each one. The flags are in #REGa, and the priority is in #REGc.
@ $921B label=Fill_Cells
  $921B,$03 Write the flags to the cell.
  $921E,$03 Write the priority to the cell.
  $9221,$02 Move to the next cell.
  $9223,$02 Decrease the cell counter by one and loop back to #R$921B until it
. is zero.
  $9225,$01 Return.

c $9226 Draw Scenery Sprites
@ $9226 label=Draw_ScenerySprites
D $9226 Draws a list of fixed sprites. Each entry in the list is:
. #TABLE(default,centre,centre)
. { =h Bytes | =h Meaning }
. { #N$01-#N$02 | Sprite definition }
. { #N$03-#N$04 | Position (address in the cell pointer table) }
. { #N$05 | Attribute }
. TABLE#
. Set *#R$99B8 and *#R$926E before calling this.
R $9226 B Number of sprites
R $9226 IX Pointer to the list of sprites
  $9226,$01 Stash the sprite counter on the stack.
  $9227,$06 Write the attribute to *#R$99AA.
N $922D Build the sprite, using the first frame of its definition.
  $922D,$02 Use the first frame.
  $922F,$06 Fetch the sprite definition address.
  $9235,$02 Stash the list pointer on the stack.
  $9237,$03 Copy the sprite definition address to #REGix (using the stack).
  $923A,$03 Call #R$95C6.
  $923D,$02 Restore the list pointer from the stack.
N $923F Draw the sprite at its position.
  $923F,$06 Fetch the position and store it in #REGhl.
  $9245,$06 Fetch the sprite definition address and store it in #REGbc.
  $924B,$02 Use the first frame.
  $924D,$02 Stash the list pointer on the stack.
  $924F,$03 Call #R$9427.
  $9252,$02 Restore the list pointer from the stack.
  $9254,$05 Move to the next sprite in the list.
  $9259,$04 Fetch the length of each sprite from *#R$926E.
N $925D The whole playarea is about to be drawn, so empty the redraw list.
  $925D,$06 Write #R$99F0 to *#R$99A7.
  $9263,$07 Add the length of this sprite to *#R$99B8.
  $926A,$01 Restore the sprite counter from the stack.
  $926B,$02 Decrease the sprite counter by one and loop back to #R$9226 until
. all of the sprites are drawn.
  $926D,$01 Return.

g $926E Scenery Sprite Length
@ $926E label=ScenerySprite_Length
D $926E The number of bytes needed by each scenery sprite, which is #N$08 for
. every cell it covers. Used by the routine at #R$9226.
W $926E,$02

c $9270 Play Sub-Game
@ $9270 label=Play_SubGame
D $9270 Runs the current sub-game until it's finished.
N $9270 Keep the stack pointer, so that the sub-game can be left from anywhere.
  $9270,$04 Write #REGsp to *#R$99AE.
  $9274,$09 Write *#R$99E2 to *#R$99AC and *#R$99AD.
  $927D,$06 Write *#R$99EE to *#R$99AA.
  $9283,$09 Set the delay before the first piece of rubbish falls to #N$01.
N $928C Draw Trashman at the starting position.
  $928C,$06 Write #R$7208 to *#R$99B8.
  $9292,$03 Call #R$9346.
  $9295,$05 Write #N$00 to *#R$99AB.
  $929A,$06 Write *#R$99EF to *#R$7207.
N $92A0 The main loop of every sub-game, which runs once each frame.
@ $92A0 label=Play_SubGame_Loop
  $92A0,$03 Call #R$8079.
  $92A3,$07 Decrease *#R$7207 by one and jump to #R$92B0 if it hasn't gone below
. zero.
  $92AA,$06 Write *#R$99EF to *#R$7207.
N $92B0 Draw whatever changed during the last frame, then move everything.
@ $92B0 label=Play_SubGame_Update
  $92B0,$03 Call #R$953F.
  $92B3,$07 Write #R$99F0 to *#R$99A7, to empty the redraw list.
  $92BA,$03 Call #R$92C5.
N $92BD Self-modifying code; see #R$9052. This calls the handler for the active
. location.
  $92BD,$03 Call the location handler.
  $92C0,$03 Call #R$9634.
  $92C3,$02 Jump to #R$92A0.

c $92C5 Handler: Trashman
@ $92C5 label=Handler_Trashman
D $92C5 Moves Trashman using the controls, and picks up any rubbish in the way.
  $92C5,$06 Return if *#R$7207 is not zero, as it isn't time to move yet.
  $92CB,$06 Write *#R$99EE to *#R$99AA.
  $92D1,$03 Point #REGhl at Trashman's state: #R$7200.
  $92D4,$03 Call #R$9439.
  $92D7,$04 Point #REGix at Trashman's state: #R$7200.
  $92DB,$06 Jump to #R$931E if Trashman is bending down.
N $92E1 Is Trashman unsteady? This is set by collecting the wrong sort of
. rubbish; see #R$939D.
  $92E1,$07 Jump to #R$9303 if *#R$7238 is zero.
  $92E8,$04 Decrease *#R$7238 by one.
  $92EC,$04 Jump to #R$9303 if bit 2 of the counter is set, so the player has
. control for half of the time.
  $92F0,$02,b$01 Keep only bits 0-1.
  $92F2,$02 Test for one move in every four.
  $92F4,$03 Fetch Trashman's frame from *#R$7206, to keep going in the same
. direction.
  $92F7,$03 Call #R$9619 on that one move, for a random direction instead.
  $92FA,$02,b$01 Keep only bits 3-4 (the direction).
  $92FC,$01 Store the direction in #REGe.
  $92FD,$04 Point #REGix at Trashman's state: #R$7200.
  $9301,$02 Jump to #R$9309.
N $9303 Trashman is under the player's control.
@ $9303 label=Handler_Trashman_Controls
  $9303,$03 Call #R$936C.
  $9306,$03 Return if "fire" was pressed.
N $9309 Has the direction changed?
@ $9309 label=Handler_Trashman_Direction
  $9309,$03 Fetch Trashman's frame from *#R$7206.
  $930C,$02,b$01 Keep only bits 3-4 (the direction).
  $930E,$03 Jump to #R$9316 if Trashman is already facing this way.
N $9311 Trashman isn't taking a step this time.
@ $9311 label=Handler_Trashman_Stand
  $9311,$03 Write the direction to Trashman's frame, which also makes Trashman
. stand still.
  $9314,$02 Jump to #R$933B.
N $9316 Trashman is facing the right way, so alternate between standing and
. taking a step.
@ $9316 label=Handler_Trashman_Walk
  $9316,$06 Jump to #R$9324 if Trashman isn't in the middle of a step.
  $931C,$02 Jump to #R$9311.
N $931E Bending down only lasts for one move.
@ $931E label=Handler_Trashman_StandUp
  $931E,$04 Clear the "bending down" bit from Trashman's frame.
  $9322,$02 Jump to #R$933B.
N $9324 See what is in the next cell.
@ $9324 label=Handler_Trashman_Step
  $9324,$03 Fetch Trashman's position from *#R$7201.
  $9327,$03 Call #R$9375.
  $932A,$03 Return if someone is in the way.
  $932D,$04 Jump to #R$935C if there is some rubbish here.
  $9331,$03 Return if the scenery is solid.
  $9334,$03 Write the new position to *#R$7204.
  $9337,$04 Set the "taking a step" bit in Trashman's frame.
N $933B Move Trashman, by erasing the old frame and drawing the new one.
@ $933B label=Redraw_Trashman
  $933B,$04 Point #REGix at Trashman's state: #R$7200.
  $933F,$04 Point #REGbc at Trashman's sprites, using *#R$99BA.
  $9343,$03 Call #R$9403.
N $9346 Draw Trashman's new frame at the new position.
@ $9346 label=Draw_Trashman
  $9346,$03 Fetch Trashman's frame from *#R$7206.
  $9349,$04 Point #REGix at Trashman's sprites, using *#R$99BA.
  $934D,$03 Call #R$95C6.
  $9350,$04 Point #REGix at Trashman's state: #R$7200.
  $9354,$04 Point #REGbc at Trashman's sprites, using *#R$99BA.
  $9358,$03 Call #R$941E.
  $935B,$01 Return.
N $935C Pick up the rubbish.
@ $935C label=Handler_Trashman_PickUp
  $935C,$04 Set the "bending down" bit in Trashman's frame.
  $9360,$03 Call #R$939D.
  $9363,$07 Write #R$7208 to *#R$99B8.
  $936A,$02 Jump to #R$933B.
N $936C Read the controls, and leave Trashman alone if nothing is pressed. #REGe
. holds the control code when this returns.
@ $936C label=Read_TrashmanControls
  $936C,$03 Call #R$85E7.
  $936F,$04 Return if there was any input.
  $9373,$01 Discard the return address, to return from #R$92C5 instead.
  $9374,$01 Return.

c $9375 Get Next Cell
@ $9375 label=Get_NextCell
D $9375 Finds the neighbouring cell in the direction which is being faced, and
. fetches its flags. The flags are described at #R$6000.
R $9375 HL Current position
R $9375 IX Pointer to the character
R $9375 O:A Flags for the neighbouring cell
R $9375 O:HL The neighbouring position
  $9375,$03 Fetch the frame from *#REGix+#N$03.
N $9378 This entry point is for when the direction is already in #REGa.
@ $9378 label=Get_NextCell_InDirection
  $9378,$02,b$01 Keep only bits 3-4 (the direction).
  $937A,$05 Create an offset into the table in #REGbc.
  $937F,$02 Stash the character pointer on the stack.
  $9381,$06 Point #REGix at the entry for this direction in #R$99B0.
  $9387,$06 Fetch the distance to the neighbouring cell.
  $938D,$01 Add it to the current position.
  $938E,$01 Stash the neighbouring position on the stack.
  $938F,$03 Copy the neighbouring position to #REGix (using the stack).
  $9392,$06 Fetch the address of the topmost item in this cell.
  $9398,$01 Fetch its flags.
  $9399,$01 Restore the neighbouring position from the stack.
  $939A,$02 Restore the character pointer from the stack.
  $939C,$01 Return.

c $939D Collect Rubbish
@ $939D label=Collect_Rubbish
D $939D Removes a piece of rubbish from the playarea, and pays the player for
. it.
R $939D HL Position of the rubbish
  $939D,$02 Copy the position to #REGbc.
  $939F,$03 Each entry in the list is #N($000A,$04,$04) bytes long.
  $93A2,$04 Point #REGix at the list of rubbish: #R$7E00.
N $93A6 Find the piece of rubbish which is at this position.
@ $93A6 label=Collect_Rubbish_Loop
  $93A6,$06 Jump to #R$93B7 if this entry isn't in use.
  $93AC,$0B Jump to #R$93BB if this is the right piece of rubbish.
N $93B7 This isn't the right piece of rubbish, so try the next one.
@ $93B7 label=Collect_Rubbish_Next
  $93B7,$02 Move to the next entry.
  $93B9,$02 Jump to #R$93A6.
N $93BB Rubbish which uses the first tile of the location's own tile set makes
. Trashman unsteady. This is a full mug in Munich.
@ $93BB label=Collect_Rubbish_Found
  $93BB,$06 Fetch the graphic address of the rubbish.
  $93C1,$04 Fetch the address of the first tile from *#R$99C6.
  $93C5,$04 Jump to #R$93CE if they are different.
  $93C9,$05 Write #N$80 to *#R$7238.
N $93CE Take the rubbish away, and count it.
@ $93CE label=Collect_Rubbish_Remove
  $93CE,$04 Mark this entry as unused.
  $93D2,$03 Call #R$93E9.
  $93D5,$09 Decrease *#R$99AB by one (in BCD).
  $93DE,$05 Write #N$01 to *#R$7200, which means that some rubbish was
. collected.
N $93E3 #HTML(#AUDIO0(rubbish-collected.wav)(#INCLUDE(RubbishCollected)))
  $93E3,$05 Set bit 3 ("rubbish collected" noise) of *#R$EFFF.
  $93E8,$01 Return.

c $93E9 Erase Rubbish
@ $93E9 label=Erase_Rubbish
D $93E9 Removes the sprite cells of a piece of rubbish from the playarea.
R $93E9 BC Position of the rubbish
R $93E9 IX Pointer to the entry in the rubbish list
  $93E9,$08 Point #REGde at the sprite cells of this piece of rubbish.
  $93F1,$06 Write #R$9478 to *#R$9462(#N$9463).
  $93F7,$02 Copy the position to #REGhl.
  $93F9,$04 Point #REGix at the rubbish sprite, using *#R$99CF.
  $93FD,$02 Use the first frame.
  $93FF,$03 Call #R$9447.
  $9402,$01 Return.

c $9403 Erase Character
@ $9403 label=Erase_Character
D $9403 Removes a character's sprite from its previous position.
R $9403 BC Pointer to the sprite definitions
R $9403 IX Pointer to the character
  $9403,$06 Fetch the previous position.
  $9409,$03 Fetch the previous frame.
  $940C,$07 Write #R$9478 to *#R$9462(#N$9463).
  $9413,$04 Point #REGde at the sprite cells, using *#R$99B8.
  $9417,$03 Copy the sprite definitions pointer to #REGix (using the stack).
  $941A,$03 Call #R$9447.
  $941D,$01 Return.

c $941E Draw Character
@ $941E label=Draw_Character
D $941E Adds a character's sprite to the playarea, at its current position.
R $941E BC Pointer to the sprite definitions
R $941E IX Pointer to the character
  $941E,$06 Fetch the current position.
  $9424,$03 Fetch the current frame.
N $9427 This entry point is for when the position and the frame are already in
. #REGhl and #REGa.
@ $9427 label=Draw_Sprite
  $9427,$07 Write #R$94CC to *#R$9462(#N$9463).
  $942E,$04 Point #REGde at the sprite cells, using *#R$99B8.
  $9432,$03 Copy the sprite definitions pointer to #REGix (using the stack).
  $9435,$03 Call #R$9447.
  $9438,$01 Return.

c $9439 Prepare To Move Character
@ $9439 label=Prepare_ToMoveCharacter
D $9439 Copies the position and frame of a character to its previous position
. and frame, then points *#R$99B8 at its sprite cells.
R $9439 HL Pointer to the character
  $9439,$09 Copy the position and the frame to the previous ones.
  $9442,$01 Skip over the delay counter.
  $9443,$03 Write #REGhl to *#R$99B8.
  $9446,$01 Return.

c $9447 Process Sprite Cells
@ $9447 label=Process_SpriteCells
D $9447 Runs either #R$9478 or #R$94CC for every cell of a sprite, going down
. each column in turn. A sprite definition is:
. #TABLE(default,centre,centre)
. { =h Bytes | =h Meaning }
. { #N$01-#N$02 | Graphics address }
. { #N$03 | Width (in cells) }
. { #N$04 | Height (in cells) }
. { #N$05-#N$06 | Address of the flags and priority bytes }
. { #N$07-#N$08 | Distance from the position to the top left cell }
. TABLE#
R $9447 A Frame (offset to the sprite definition)
R $9447 DE Pointer to the sprite cells
R $9447 HL Position
R $9447 IX Pointer to the sprite definitions
  $9447,$05 Move to the sprite definition for this frame.
  $944C,$07 Move #REGhl to the top left cell of the sprite.
  $9453,$06 Set the column counter (#REGc) and the row counter (#REGb).
  $9459,$03 Copy the position to #REGix (using the stack).
N $945C Work across the sprite, one column at a time.
@ $945C label=Process_SpriteCells_Column
  $945C,$03 Stash the counters and the top of this column on the stack.
N $945F Work down the column, one cell at a time.
@ $945F label=Process_SpriteCells_Cell
  $945F,$03 Stash the counters and the position on the stack.
N $9462 Self-modifying code; this jumps to either #R$9478 or #R$94CC.
  $9462,$03 Jump to #R$94CC.

c $9465 Move To Next Sprite Cell
@ $9465 label=Next_SpriteCell
D $9465 The loop control for #R$9447.
R $9465 DE Pointer to the sprite cell
R $9465 IX Position of the cell below
  $9465,$05 Move to the next sprite cell.
  $946A,$01 Restore the counters from the stack.
  $946B,$02 Decrease the row counter by one and loop back to #R$945F until the
. column is done.
  $946D,$02 Restore the top of this column from the stack.
  $946F,$04 Move to the next column.
  $9473,$01 Restore the counters from the stack.
  $9474,$01 Decrease the column counter by one.
  $9475,$02 Jump to #R$945C until all of the columns are done.
  $9477,$01 Return.

c $9478 Erase Sprite Cell
@ $9478 label=Erase_SpriteCell
D $9478 Removes a sprite cell from the chain of items at a position. Every item
. above it has a copy of its flags, so these are removed as well.
R $9478 DE Pointer to the sprite cell
R $9478 IX Position (address in the cell pointer table)
  $9478,$03 Fetch the flags and the priority of the sprite cell.
  $947B,$02,b$01 Keep only bits 3-7 (the flags).
  $947D,$03 Write the flags to *#R$99A9.
  $9480,$03 Set #REGbc to #N($0005,$04,$04), the distance to the "item below"
. pointer.
N $9483 Work down through the items in the chain.
@ $9483 label=Erase_SpriteCell_Loop
  $9483,$06 Fetch the address of the next item in the chain.
  $9489,$02 Mark the item as needing to be redrawn.
  $948B,$01 Stash the item address on the stack.
  $948C,$05 Jump to #R$94AA if this is the sprite cell to remove.
  $9491,$02 Restore the item address from the stack.
  $9493,$09 Remove the flags of the sprite cell from this item.
  $949C,$07 Jump to #R$94A7 if this is the background, so there is nothing
. below.
  $94A3,$02 Point #REGix at the "item below" pointer.
  $94A5,$02 Jump to #R$9483.
N $94A7 The sprite cell isn't in the chain, as it was completely hidden.
@ $94A7 label=Erase_SpriteCell_Hidden
  $94A7,$01 Restore the position from the stack.
  $94A8,$02 Jump to #R$94C3.
N $94AA Take the sprite cell out of the chain.
@ $94AA label=Erase_SpriteCell_Remove
  $94AA,$01 Restore the item address from the stack.
  $94AB,$0A Point the item above at the item below.
  $94B5,$03 Mark the item below as needing to be redrawn.
  $94B8,$01 Restore the position from the stack.
  $94B9,$0A Add the position to the redraw list.
N $94C3 Move down to the next row.
@ $94C3 label=Erase_SpriteCell_Next
  $94C3,$06 Point #REGix at the position of the cell below.
  $94C9,$03 Jump to #R$9465.

c $94CC Draw Sprite Cell
@ $94CC label=Draw_SpriteCell
D $94CC Adds a sprite cell to the chain of items at a position. Items with a
. higher priority stay on top of it.
R $94CC DE Pointer to the sprite cell
R $94CC IX Position (address in the cell pointer table)
  $94CC,$02 Fetch the flags and the priority of the sprite cell.
  $94CE,$02,b$01 Keep only bits 0-2 (the priority).
  $94D0,$03 Write the priority to *#R$99A9.
N $94D3 Find the first item which the sprite cell should be in front of.
@ $94D3 label=Draw_SpriteCell_Loop
  $94D3,$06 Fetch the address of the next item in the chain.
  $94D9,$03 Stash the pointer and the item address on the stack.
  $94DC,$02 Mark the item as needing to be redrawn.
  $94DE,$02 Fetch the priority of the item.
  $94E0,$02,b$01 Keep only bits 0-2.
  $94E2,$04 Compare it with *#R$99A9.
  $94E6,$01 Restore the item address from the stack.
  $94E7,$02 Jump to #R$9526 if the item has an equal or higher priority.
N $94E9 Insert the sprite cell into the chain here.
  $94E9,$01 Move back to the start of the sprite cell.
  $94EA,$06 Point the item above (or the table) at the sprite cell.
  $94F0,$03 Copy the sprite cell address to #REGix (using the stack).
  $94F3,$06 Point the sprite cell at the item below.
  $94F9,$03 Fetch the flags of the sprite cell.
  $94FC,$02,b$01 Keep only bits 3-7.
  $94FE,$02 Mark the sprite cell as needing to be redrawn.
  $9500,$04 Merge in the flags from the item below.
  $9504,$05 Fetch the attribute from the item below.
  $9509,$02,b$01 Keep only bits 3-7 (everything except the INK).
  $950B,$06 Merge in the INK of the sprite cell.
  $9511,$02 Restore the position from the stack.
  $9513,$0A Add the position to the redraw list.
N $951D Move down to the next row.
@ $951D label=Draw_SpriteCell_Next
  $951D,$06 Point #REGix at the position of the cell below.
  $9523,$03 Jump to #R$9465.
N $9526 This item stays in front, so it only takes a copy of the flags.
@ $9526 label=Draw_SpriteCell_Behind
  $9526,$01 Fetch the flags of the sprite cell.
  $9527,$02,b$01 Keep only bits 3-7.
  $9529,$02 Merge them into the flags of the item.
  $952B,$04 Point #REGhl at the "item below" pointer.
  $952F,$03 Test if this is the background, so there is nothing below.
  $9532,$02 Tidy up the stack.
  $9534,$02 Jump to #R$953B if it is the background.
  $9536,$03 Copy the "item below" pointer to #REGix (using the stack).
  $9539,$02 Jump to #R$94D3.
N $953B The sprite cell is completely hidden, so it isn't added to the chain.
@ $953B label=Draw_SpriteCell_Hidden
  $953B,$01 Move back to the start of the sprite cell.
  $953C,$01 Restore the position from the stack.
  $953D,$02 Jump to #R$951D.

c $953F Redraw Changed Cells
@ $953F label=Redraw_ChangedCells
D $953F Draws every cell in the redraw list at #R$99F0.
  $953F,$0A Return if the redraw list is empty.
  $9549,$03 Divide the length of the list by two, to set a counter in #REGb.
  $954C,$03 Point #REGhl at the start of the redraw list: #R$99F0.
N $954F Each entry in the list is the position of one cell.
@ $954F label=Redraw_ChangedCells_Loop
  $954F,$01 Stash the cell counter on the stack.
  $9550,$04 Fetch a position from the list.
  $9554,$03 Write the list pointer to *#R$99A7.
  $9557,$01 Move the position to #REGhl.
  $9558,$03 Call #R$9562.
  $955B,$03 Restore the list pointer from *#R$99A7.
  $955E,$01 Restore the cell counter from the stack.
  $955F,$02 Decrease the cell counter by one and loop back to #R$954F until the
. list is done.
  $9561,$01 Return.

c $9562 Draw Cell
@ $9562 label=Draw_Cell
D $9562 Merges the graphics of every item at a position, then draws the result
. to the screen. Does nothing if the cell hasn't changed since it was last
. drawn.
R $9562 HL Position (address in the cell pointer table)
  $9562,$01 Stash the position on the stack.
  $9563,$04 Fetch the address of the topmost item.
  $9567,$04 Jump to #R$95A5 if it doesn't need to be redrawn.
  $956B,$02 Mark the item as drawn.
  $956D,$05 Fetch the graphic address of the item.
  $9572,$05 Write the attribute of the item to *#R$99A9.
  $9577,$02 Stash the "item below" pointer on the stack.
  $9579,$09 Copy the graphic to #R$99BC.
N $9582 Merge in the graphics of the items below.
@ $9582 label=Draw_Cell_Loop
  $9582,$02 Restore the "item below" pointer from the stack.
  $9584,$07 Jump to #R$95A7 if there is nothing below.
  $958B,$04 Fetch the address of the item below.
  $958F,$05 Fetch its graphic address.
  $9594,$03 Stash its own "item below" pointer on the stack.
  $9597,$02 Set a counter in #REGb for #N$08 pixel lines.
  $9599,$03 Point #REGhl at the buffer for this cell: #R$99BC.
N $959C Merge the pixels, so that what's below shows through the gaps.
@ $959C label=Draw_Cell_Merge
  $959C,$03 Merge the pixel line into the buffer.
  $959F,$02 Move to the next pixel line.
  $95A1,$02 Decrease the pixel line counter by one and loop back to #R$959C
. until it is zero.
  $95A3,$02 Jump to #R$9582.
N $95A5 This cell hasn't changed.
@ $95A5 label=Draw_Cell_Unchanged
  $95A5,$01 Tidy up the stack.
  $95A6,$01 Return.
N $95A7 The graphic is ready, so work out where it goes on the screen.
@ $95A7 label=Draw_Cell_ToScreen
  $95A7,$03 Point #REGde at the buffer for this cell: #R$99BC.
  $95AA,$01 Restore the position from the stack.
M $95AB,$0A Convert the position into an attribute buffer address.
  $95AB,$05
  $95B0,$02,b$01 Keep only bits 0-1, 3-4 and 6-7.
  $95B2,$02,b$01 Set bit 6.
  $95B4,$01
  $95B5,$04 Write *#R$99A9 to the attribute buffer.
  $95B9,$08 Convert the attribute buffer address into a screen buffer address.
  $95C1,$01 Exchange the graphic and the screen buffer addresses.
  $95C2,$03 Call #R$915A.
  $95C5,$01 Return.

c $95C6 Build Sprite
@ $95C6 label=Build_Sprite
D $95C6 Fills in the sprite cells for one frame of a sprite. The layout of a
. sprite cell is described at #R$6000, and a sprite definition at #R$9447.
R $95C6 A Frame (offset to the sprite definition)
R $95C6 IX Pointer to the sprite definitions
  $95C6,$05 Move to the sprite definition for this frame.
  $95CB,$06 Fetch the width and the height.
  $95D1,$02 Start from zero.
N $95D3 Multiply the width by the height, by adding.
@ $95D3 label=Build_Sprite_CountCells
  $95D3,$01 Add the height.
  $95D4,$02 Decrease the width by one and loop back to #R$95D3 until it is zero.
  $95D6,$01 Store the number of cells in #REGb.
  $95D7,$04 Fetch the attribute from *#R$99AA.
  $95DB,$06 Fetch the graphics address.
  $95E1,$06 Fetch the address of the flags and priority bytes.
  $95E7,$04 Point #REGix at the sprite cells, using *#R$99B8.
N $95EB Fill in one sprite cell at a time.
@ $95EB label=Build_Sprite_Loop
  $95EB,$01 Stash the cell counter and the attribute on the stack.
  $95EC,$04 Write the flags and the priority to the sprite cell.
  $95F0,$06 Write the graphic address to the sprite cell.
  $95F6,$03 Write the attribute to the sprite cell.
  $95F9,$05 Move to the next sprite cell.
  $95FE,$01 Move to the next graphic.
  $95FF,$01 Move to the next flags and priority byte.
  $9600,$01 Restore the cell counter and the attribute from the stack.
  $9601,$02 Decrease the cell counter by one and loop back to #R$95EB until all
. of the cells are done.
  $9603,$01 Return.

c $9604 Check Playarea Edge
@ $9604 label=Check_PlayareaEdge
D $9604 Used to remove the characters which have walked off the playarea.
R $9604 HL Position
R $9604 O:F Zero flag set if the position is at an edge
  $9604,$05 Jump to #R$960F if the position could be on the bottom row.
  $9609,$04 Return if this is above the playarea.
  $960D,$02 Jump to #R$9613.
N $960F Check the bottom row.
@ $960F label=Check_PlayareaEdge_Bottom
  $960F,$04 Return if this is below the playarea.
N $9613 Check the leftmost and the rightmost columns.
@ $9613 label=Check_PlayareaEdge_Sides
  $9613,$03 Add #N($02), so that the rightmost column wraps around to zero.
  $9616,$02,b$01 Keep only bits 2-5, which are all zero for both of the edges.
  $9618,$01 Return.

c $9619 Get Random Number
@ $9619 label=Get_RandomNumber
D $9619 Shifts the lowest nine bits of the value at #R$99A5 left by one bit. The
. new bit 0 is bit 8 exclusive-ORed with bit 4.
R $9619 O:A Random number
R $9619 O:IX Pointer to #R$99A5
  $9619,$04 Point #REGix at the random number: #R$99A5.
  $961D,$04 Rotate bit 0 of the high byte into the carry flag.
  $9621,$06 Jump to #R$9628 if bit 4 of the low byte is not set.
  $9627,$01 Invert the carry flag.
N $9628 The carry flag is now the new bit for the end of the seed.
@ $9628 label=Get_RandomNumber_Rotate
  $9628,$08 Shift the lowest nine bits left, with the carry flag becoming bit 0.
  $9630,$03 Fetch the low byte of the seed.
  $9633,$01 Return.

c $9634 Handler: Cash And Score
@ $9634 label=Handler_CashAndScore
D $9634 Runs once for each move Trashman makes. Being in a location costs money
. all of the time, and costs more when there is a lot of rubbish lying around.
  $9634,$06 Return if *#R$7207 is not equal to #N$01.
  $963A,$03 Point #REGhl at the timer for the running costs: #R$99A4.
  $963D,$04 Point #REGix at Trashman's state: #R$7200.
  $9641,$03 Decrease *#R$99A4 by one and jump to #R$9679 if it is not zero.
  $9644,$02 Write #N$05 to *#R$99A4.
N $9646 Is there a message which needs to be cleared?
  $9646,$07 Jump to #R$965B if *#R$99A3 is zero.
  $964D,$04 Decrease *#R$99A3 by one.
  $9651,$02 Jump to #R$965B if it is not zero.
  $9653,$02 Set a counter in #REGc for two lines of characters.
  $9655,$03 Point #REGhl at the message lines: #N$50C0 (screen buffer).
  $9658,$03 Call #R$8A76.
N $965B Take the running costs, which are one more than the tens digit of the
. number of pieces of rubbish.
@ $965B label=Handler_RunningCosts
  $965B,$03 Point #REGhl at the running costs: #R$99D9.
  $965E,$03 Fetch the number of pieces of rubbish from *#R$99AB.
  $9661,$08 Shift the tens digit down into bits 0-3.
  $9669,$01 Add one.
  $966A,$01 Write the cost to *#R$99D9.
  $966B,$03 Point #REGde at the player's cash balance: #R$EFF7.
  $966E,$02 Set a counter in #REGb for #N$02 bytes.
  $9670,$03 Call #R$96FE.
  $9673,$02 Jump to #R$96EB if the player did not have enough cash.
  $9675,$04 Set the "cash has changed" bit in *#R$7200.
N $9679 Has Trashman collected any rubbish?
@ $9679 label=Handler_RubbishCollected
  $9679,$06 Jump to #R$96B1 if not.
  $967F,$03 Point #REGde at the player's cash balance: #R$EFF7.
  $9682,$03 Point #REGhl at the cash earned: #R$99DB.
  $9685,$02 Set a counter in #REGb for #N$02 bytes.
  $9687,$03 Call #R$9708.
  $968A,$03 Point #REGde at the player's score: #R$EFF4.
  $968D,$03 Point #REGhl at the points earned: #R$99DD.
  $9690,$02 Set a counter in #REGb for #N$03 bytes.
  $9692,$03 Call #R$9708.
N $9695 Print the new score.
  $9695,$03 Point #REGde at where to print it: #N$4021 (screen buffer).
  $9698,$03 Set the number of digits per byte and the number of bytes in #REGbc.
  $969B,$03 Point #REGhl at the most significant byte of the score: #R$EFF6.
  $969E,$03 Call #R$9712.
  $96A1,$06 Decrease *#R$99AD by one and jump to #R$96B1 if there is still some
. rubbish left to collect.
N $96A7 Everything has been collected, so this location is complete.
  $96A7,$05 Set bit 0 ("Location Cleaned Up") of *#R$EFFA.
  $96AC,$04 Restore the stack pointer from *#R$99AE, to leave the sub-game.
  $96B0,$01 Return.
N $96B1 Has Trashman bumped into anyone?
@ $96B1 label=Handler_CheckCollision
  $96B1,$06 Jump to #R$96BF if so.
  $96B7,$06 Jump to #R$96E6 if the cash hasn't changed.
  $96BD,$02 Jump to #R$96DA.
N $96BF Trashman bumped into someone, so pay the fine and print what they say.
@ $96BF label=Handler_PayFine
  $96BF,$03 Point #REGde at the player's cash balance: #R$EFF7.
  $96C2,$03 Point #REGhl at the fine: #R$99E0.
  $96C5,$02 Set a counter in #REGb for #N$02 bytes.
  $96C7,$03 Call #R$96FE.
  $96CA,$02 Jump to #R$96EB if the player did not have enough cash.
  $96CC,$05 Write #N$05 to *#R$99A3.
  $96D1,$03 Point #REGhl at what they say, using *#R$99D7.
  $96D4,$03 Point #REGde at the message lines: #N$50C0 (screen buffer). This
. isn't used, as #R$9754 sets its own address.
  $96D7,$03 Call #R$9754.
N $96DA Print the new cash balance.
@ $96DA label=Print_CashBalance
  $96DA,$03 Point #REGde at where to print it: #N$403B (screen buffer).
  $96DD,$03 Set the number of digits per byte and the number of bytes in #REGbc.
  $96E0,$03 Point #REGhl at the most significant byte of the cash balance:
. #R$EFF8.
  $96E3,$03 Call #R$9712.
N $96E6 Everything has been dealt with, so clear all of the state bits.
@ $96E6 label=Handler_ClearStatus
  $96E6,$04 Write #N$00 to *#R$7200.
  $96EA,$01 Return.
N $96EB The player has run out of money.
@ $96EB label=Handler_OutOfCash
  $96EB,$06 Write #N($0000,$04,$04) to *#R$EFF7.
  $96F1,$03 Call #R$96DA.
  $96F4,$05 Set bit 4 ("Stranded") of *#R$EFFA.
  $96F9,$04 Restore the stack pointer from *#R$99AE, to leave the sub-game.
  $96FD,$01 Return.

c $96FE Spend Money
@ $96FE label=Spend_Money
D $96FE Subtracts one BCD number from another.
R $96FE B Number of bytes
R $96FE DE Pointer to the player's cash
R $96FE HL Pointer to cost to deduct
R $96FE O:F Carry flag set if there wasn't enough cash
  $96FE,$01 Clear the carry flag ready for the subtraction.
N $96FF Subtract two digits at a time, starting with the lowest.
@ $96FF label=Spend_Money_Loop
  $96FF,$01 Fetch the next two digits of the player's cash.
N $9700 See #POKE(dont_spend_money,Don't Spend Money) and
. #POKE(dont_spend_money_alt,Don't Spend Money (alt)).
  $9700,$01 Subtract the two digits of the cost (with the carry flag).
  $9701,$01 Decimal adjust the result, as the cash is stored as BCD.
  $9702,$01 Write the result back to the player's cash.
  $9703,$02 Move both of the pointers to the next byte.
  $9705,$02 Decrease the byte counter by one and loop back to #R$96FF until it
. is zero.
  $9707,$01 Return.

c $9708 Add Money
@ $9708 label=Add_Money
D $9708 Adds one BCD number to another.
R $9708 B Number of bytes
R $9708 DE Pointer to the player's cash or score
R $9708 HL Pointer to the amount to add
  $9708,$01 Clear the carry flag ready for the addition.
N $9709 Add two digits at a time, starting with the lowest.
@ $9709 label=Add_Money_Loop
  $9709,$01 Fetch the next two digits of the player's cash or score.
  $970A,$01 Add the two digits of the amount (with the carry flag).
  $970B,$01 Decimal adjust the result, as the values are stored as BCD.
  $970C,$01 Write the result back to the player's cash or score.
  $970D,$02 Move both of the pointers to the next byte.
  $970F,$02 Decrease the byte counter by one and loop back to #R$9709 until it
. is zero.
  $9711,$01 Return.

c $9712 Print Numbers
@ $9712 label=Print_Numbers
D $9712 Prints a BCD number, with spaces in place of any leading zeroes.
R $9712 B Number of digits per byte
R $9712 C Number of bytes
R $9712 DE Screen buffer address
R $9712 HL Pointer to the most significant byte of the number
  $9712,$04 Point #REGix at Trashman's state: #R$7200.
  $9716,$04 Set bit 3 of *#R$7200, to skip the leading zeroes.
N $971A Each byte holds two digits, with the higher one first.
@ $971A label=Print_Numbers_Byte
  $971A,$01 Stash the digit and byte counters on the stack.
  $971B,$02 Set the upper four bits of #REGa so that each digit becomes its
. character code.
N $971D Print one digit at a time.
@ $971D label=Print_Numbers_Digit_Loop
  $971D,$01 Stash the digit and byte counters on the stack.
  $971E,$02 Fetch the next digit from *#REGhl.
  $9720,$02 Stash the number pointer and the digit on the stack.
  $9722,$04 Jump to #R$9732 if the digit is "0".
  $9726,$04 Reset bit 3 of *#R$7200, as any more zeroes must be printed.
  $972A,$06 Multiply the character code by #N($08), to give the offset into the
. font.
  $9730,$02 Jump to #R$973D.
N $9732 This digit is a zero. Print a space instead if nothing but zeroes have
. been printed so far.
@ $9732 label=Print_Numbers_Zero
  $9732,$04 Are the leading zeroes still being skipped?
  $9736,$03 Use the font offset for a space.
  $9739,$02 Jump to #R$973D if this is a leading zero.
  $973B,$02 Use the font offset for "0" instead.
N $973D Turn the digit into the address of its graphic, then print it.
@ $973D label=Print_Numbers_PrintDigit
  $973D,$04 Point #REGhl at this digit in the font at #R$F840(#N$F740).
  $9741,$01 Stash the screen buffer address on the stack.
  $9742,$03 Call #R$915A.
  $9745,$01 Restore the screen buffer address from the stack.
  $9746,$01 Move one character to the right.
  $9747,$03 Restore the digit, the number pointer and the counters from the
. stack.
  $974A,$02 Decrease the digit counter by one and loop back to #R$971D until it
. is zero.
  $974C,$02 Finish restoring *#REGhl.
  $974E,$01 Restore the digit and byte counters from the stack.
  $974F,$01 Move to the next byte, which has the lower digits.
  $9750,$03 Decrease the byte counter by one and jump back to #R$971A until it
. is zero.
  $9753,$01 Return.

c $9754 Print Sub-Game Message
@ $9754 label=Print_SubGameMessage
D $9754 Prints a message below the playarea, then clears whatever is left of the
. previous one.
R $9754 HL Pointer to the message
  $9754,$03 Point #REGde at where to print it: #N$50C1 (screen buffer).
  $9757,$03 Call #R$8A3D.
N $975A Clear the rest of this third of the screen.
  $975A,$04 Set a counter in #REGc for the number of characters left.
  $975E,$01 Move the screen buffer address to #REGhl.
  $975F,$03 Jump to #R$8A76.

c $9762 Drop Rubbish
@ $9762 label=Drop_Rubbish
D $9762 Adds a new piece of rubbish to the playarea, if there is room for it.
R $9762 IX Pointer to the character
  $9762,$06 Fetch the position of the character.
N $9768 This entry point is for when the position is already in #REGhl.
@ $9768 label=Drop_Rubbish_AtPosition
  $9768,$04 Fetch the address of the topmost item in this cell.
  $976C,$01 Fetch its flags.
N $976D Self-modifying code; see #R$BB05. The routine for Munich changes this to
. ignore solid scenery.
  $976D,$02,b$01 Keep only bits 0 and 4 (solid scenery, and rubbish).
  $976F,$02 Jump to #R$97A2 if there is no room for it here.
N $9771 Find an entry in the rubbish list which isn't in use.
  $9771,$03 Each entry in the list is #N($000A,$04,$04) bytes long.
  $9774,$04 Point #REGix at the list of rubbish: #R$7E00.
N $9778 Bit 0 of the state shows if an entry is in use.
@ $9778 label=Drop_Rubbish_Loop
  $9778,$06 Jump to #R$9782 if this entry is free.
  $977E,$02 Move to the next entry.
  $9780,$02 Jump to #R$9778.
N $9782 Add the rubbish to the list.
@ $9782 label=Drop_Rubbish_Add
  $9782,$04 Mark the entry as in use.
  $9786,$06 Write the position to the entry.
  $978C,$03 Call #R$97A7.
  $978F,$09 Increase *#R$99AB by one (in BCD).
  $9798,$04 Decrease *#R$99AC by one.
N $979C #HTML(#AUDIO0(rubbish-dropped.wav)(#INCLUDE(RubbishDropped)))
  $979C,$05 Set bit 2 ("rubbish dropped" noise) of *#R$EFFF.
  $97A1,$01 Return.
N $97A2 The rubbish can't go here, so remember to try again.
@ $97A2 label=Drop_Rubbish_Failed
  $97A2,$04 Set bit 3 of the character's state.
  $97A6,$01 Return.
N $97A7 Draw a piece of rubbish. #REGix points to its entry in the rubbish list.
@ $97A7 label=Draw_Rubbish
  $97A7,$02 Stash the entry pointer on the stack.
  $97A9,$09 Point *#R$99B8 at the sprite cell in this entry.
  $97B2,$02 Use the first frame.
  $97B4,$04 Point #REGix at the rubbish sprite, using *#R$99CF.
  $97B8,$03 Call #R$95C6.
  $97BB,$07 Write #R$94CC to *#R$9462(#N$9463).
  $97C2,$04 Point #REGde at the sprite cells, using *#R$99B8.
  $97C6,$02 Restore the entry pointer from the stack.
  $97C8,$06 Fetch the position of the rubbish.
  $97CE,$02 Use the first frame.
  $97D0,$04 Point #REGix at the rubbish sprite, using *#R$99CF.
  $97D4,$03 Jump to #R$9447.

c $97D7 Get Direction To Trashman
@ $97D7 label=Get_DirectionToTrashman
D $97D7 The directions are the same as the control codes in #R$85E7.
R $97D7 IX Pointer to the character
R $97D7 O:B The vertical direction (either up or down)
R $97D7 O:C The horizontal direction (either left or right)
R $97D7 O:H The vertical distance (in cells)
R $97D7 O:L The horizontal distance (in cells)
  $97D7,$09 Store the row of the character in #REGd.
  $97E0,$05 Store Trashman's row in #REGh, using *#R$7204.
  $97E5,$03 Fetch the low byte of the character's position.
  $97E8,$02,b$01 Keep only bits 1-5.
  $97EA,$02 Store the column of the character in #REGe.
  $97EC,$03 Fetch the low byte of *#R$7204.
  $97EF,$02,b$01 Keep only bits 1-5.
  $97F1,$03 Subtract the character's column from Trashman's column.
  $97F4,$03 Subtract the character's row from Trashman's row.
  $97F7,$03 Start with the directions set to down and right.
N $97FA Check the horizontal distance.
  $97FA,$04 Jump to #R$9804 if Trashman is to the right.
  $97FE,$04 Make the distance positive.
  $9802,$02 Set the horizontal direction to left.
N $9804 Check the vertical distance.
@ $9804 label=Get_DirectionToTrashman_Vertical
  $9804,$03 Return if Trashman is below.
  $9807,$04 Make the distance positive.
  $980B,$02 Set the vertical direction to up.
  $980D,$01 Return.

c $980E Handler: Falling Rubbish
@ $980E label=Handler_FallingRubbish
D $980E Moves the piece of rubbish which is falling into the playarea by two
. pixels. This only returns to the calling routine when it's time to launch
. another piece; at any other time it discards the return address, and so
. returns from the calling routine too.
  $980E,$03 Point #REGhl at the falling rubbish, using *#R$99E7.
  $9811,$05 Jump to #R$9827 if there is something falling.
  $9816,$07 Jump to #R$986D if *#R$99AB has reached the maximum of #N$50.
  $981D,$04 Point #REGix at the falling rubbish, using *#R$99E7.
  $9821,$04 Decrease the delay by one, and return if it's now zero.
  $9825,$02 Jump to #R$986D.
N $9827 Move the falling rubbish.
@ $9827 label=FallingRubbish_Move
  $9827,$02 Decrease the number of pixels left to fall by two.
  $9829,$03 Call #R$9439.
  $982C,$04 Point #REGix at the falling rubbish, using *#R$99E7.
  $9830,$03 Fetch the number of pixels left to fall.
  $9833,$02,b$01 Keep only bits 0-2.
  $9835,$02 Jump to #R$986F if it's still within the same cell.
N $9837 The rubbish has moved into the next cell down.
  $9837,$04 Point #REGbc at the falling rubbish sprites, using *#R$99E9.
  $983B,$03 Call #R$9403.
  $983E,$04 Point #REGix at the falling rubbish, using *#R$99E7.
  $9842,$0D Move the position down one row.
N $984F Has it fallen as far as it was meant to?
@ $984F label=FallingRubbish_CheckLanded
  $984F,$07 Jump to #R$985B if the rubbish hasn't landed yet.
  $9856,$03 Call #R$9762.
  $9859,$01 Discard the return address.
  $985A,$01 Return.
N $985B Draw the falling rubbish at its new position.
@ $985B label=Draw_FallingRubbish
  $985B,$04 Point #REGix at the falling rubbish sprites, using *#R$99E9.
  $985F,$03 Call #R$95C6.
  $9862,$04 Point #REGix at the falling rubbish, using *#R$99E7.
  $9866,$04 Point #REGbc at the falling rubbish sprites, using *#R$99E9.
  $986A,$03 Call #R$941E.
N $986D There is nothing more to do, so skip the rest of the calling routine.
@ $986D label=FallingRubbish_Return
  $986D,$01 Discard the return address.
  $986E,$01 Return.
N $986F Scroll the graphics down by two pixels, by moving the graphic address of
. every sprite cell back by two bytes.
@ $986F label=FallingRubbish_Scroll
  $986F,$04 Point #REGix at the falling rubbish sprites, using *#R$99E9.
  $9873,$03 Set a counter in #REGb for the height of the sprite.
  $9876,$09 Point #REGix at the graphic address of the first sprite cell.
  $987F,$02 Each sprite cell is #N$08 bytes long.
N $9881 Moving the graphic back makes the picture appear lower down in the cell.
@ $9881 label=FallingRubbish_Scroll_Loop
  $9881,$0E Move the graphic address back by two bytes.
  $988F,$02 Move to the next sprite cell.
  $9891,$02 Decrease the height counter by one and loop back to #R$9881 until it
. is zero.
  $9893,$0A Fetch the position of the falling rubbish.
  $989D,$01 Stash the position on the stack.
  $989E,$03 Call #R$9914.
  $98A1,$01 Restore the position from the stack.
  $98A2,$04 Move down one row.
  $98A6,$03 Call #R$9914.
  $98A9,$02 Jump to #R$986D.

c $98AB Choose Where Rubbish Lands
@ $98AB label=Choose_WhereRubbishLands
D $98AB If all of the rubbish has already been dropped, this discards the return
. address and so returns from the calling routine too.
R $98AB O:C The column (as an offset into a row of the cell pointer table)
R $98AB O:E The number of pixels to fall
  $98AB,$07 Jump to #R$98F0 if *#R$99AC is zero.
  $98B2,$03 Call #R$9619.
  $98B5,$04 Create an offset using the random number.
  $98B9,$05 Add it to *#R$99EB to choose a position.
  $98BE,$05 Jump to #R$98AB if this is below the playarea.
  $98C3,$05 Fetch the flags of the topmost item in this cell.
  $98C8,$02,b$01 Keep only bits 0 and 4 (solid scenery, and rubbish).
  $98CA,$02 Jump to #R$98AB if there is no room for it here.
  $98CC,$01 Move back to the start of the table entry.
  $98CD,$01 Stash the position on the stack.
N $98CE The rubbish must not land behind the scenery.
  $98CE,$0C Point #REGhl at the priority of the background cell.
  $98DA,$03 Compare the priority with #N$00.
  $98DD,$01 Restore the position from the stack.
  $98DE,$02 Jump to #R$98AB if the scenery could hide the rubbish.
  $98E0,$02 Stash the position on the stack.
  $98E2,$02,b$01 Keep only bits 1-5.
  $98E4,$01 Store the column in #REGc.
  $98E5,$06 Subtract the start of the playarea (#R$78C0) and store the row in
. #REGh.
  $98EB,$05 Multiply the row by #N$08 to give the number of pixels to fall.
N $98F0 Both ways of reaching here have one value left on the stack.
@ $98F0 label=Choose_WhereRubbishLands_Return
  $98F0,$01 Tidy up the stack (or discard the return address).
  $98F1,$01 Return.

c $98F2 Launch Falling Rubbish
@ $98F2 label=Launch_FallingRubbish
D $98F2 Sets up a new piece of falling rubbish, with a random delay before the
. next one.
R $98F2 BC Starting position
R $98F2 E Number of pixels to fall
  $98F2,$04 Point #REGix at the falling rubbish, using *#R$99E7.
  $98F6,$03 Write the number of pixels to fall.
  $98F9,$06 Write the starting position.
  $98FF,$03 Call #R$9619.
  $9902,$04 Limit the random number using *#R$99ED.
  $9906,$03 Point #REGhl at the falling rubbish, using *#R$99E7.
  $9909,$03 Call #R$9439.
  $990C,$03 Write the random number, plus one, as the delay before the next
. piece.
  $990F,$02 Use the first frame.
  $9911,$03 Jump to #R$985B.

c $9914 Mark Cell For Redrawing
@ $9914 label=Mark_CellForRedrawing
D $9914 Marks the topmost item in a cell as needing to be redrawn, and adds the
. cell to the redraw list.
R $9914 HL Position (address in the cell pointer table)
  $9914,$04 Fetch the address of the topmost item in this cell.
  $9918,$02 Mark the item as needing to be redrawn.
  $991A,$01 Move back to the start of the table entry.
  $991B,$0A Add the position to the redraw list, using *#R$99A7.
  $9925,$01 Return.

c $9926 Redraw Character
@ $9926 label=Redraw_Character
D $9926 Moves the active character, by erasing the old frame and drawing the new
. one.
  $9926,$03 Call #R$9942.
N $9929 This entry point is for when there is no old frame to erase.
@ $9929 label=Draw_ActiveCharacter
  $9929,$04 Point #REGix at the active character, using *#R$99E3.
  $992D,$03 Fetch the frame of the character.
  $9930,$04 Point #REGix at the character's sprites, using *#R$99E5.
  $9934,$03 Call #R$95C6.
  $9937,$04 Point #REGix at the active character, using *#R$99E3.
  $993B,$04 Point #REGbc at the character's sprites, using *#R$99E5.
  $993F,$03 Jump to #R$941E.

c $9942 Erase Active Character
@ $9942 label=Erase_ActiveCharacter
D $9942 Removes the active character's sprite from its previous position.
  $9942,$04 Point #REGix at the active character, using *#R$99E3.
  $9946,$04 Point #REGbc at the character's sprites, using *#R$99E5.
  $994A,$03 Jump to #R$9403.

c $994D Make Character Drop Rubbish
@ $994D label=Make_CharacterDropRubbish
D $994D Drops a piece of rubbish at the position of the active character, unless
. there is too much on the ground already or there is none left to drop.
  $994D,$06 Return if *#R$99AB is equal to #N$50.
  $9953,$06 Return if *#R$99AC is zero.
  $9959,$04 Stash *#R$99B8 on the stack.
  $995D,$04 Point #REGix at the active character, using *#R$99E3.
  $9961,$03 Call #R$9762.
  $9964,$04 Restore *#R$99B8 from the stack.
  $9968,$01 Return.

t $9969 Messaging: Unused Header
@ $9969 label=Messaging_UnusedHeader
D $9969 Nothing in the code refers to this text directly.
  $9969,$20,$1F:$01
. #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(unused-header)
  $9989,$1A Spaces, followed by a pound symbol.

g $99A3 Sub-Game Variables
@ $99A3 label=SubGame_MessageTimer
D $99A3 Used by the routines from #R$9270 onwards.
B $99A3,$01 Counts down until the message at the bottom of the screen is
. cleared.
@ $99A4 label=SubGame_CostsTimer
B $99A4,$01 Counts down until the next running costs are taken.
@ $99A5 label=RandomSeed
W $99A5,$02 The seed for #R$9619.
@ $99A7 label=RedrawList_Pointer
W $99A7,$02 Points to the end of the redraw list at #R$99F0.
@ $99A9 label=Sprite_TemporaryByte
B $99A9,$01 Holds the flags, priority or attribute of the current item.
@ $99AA label=Sprite_Attribute
B $99AA,$01 The attribute for the sprite which is being built.
@ $99AB label=Rubbish_OnGround
B $99AB,$01 The number of pieces of rubbish in the playarea (in BCD).
@ $99AC label=Rubbish_LeftToDrop
B $99AC,$01 The number of pieces of rubbish which haven't been dropped yet.
@ $99AD label=Rubbish_LeftToCollect
B $99AD,$01 The number of pieces of rubbish which haven't been collected yet.
@ $99AE label=SubGame_StackPointer
W $99AE,$02 The stack pointer to use when leaving the sub-game.
N $99B0 The distances to the neighbouring cells; right, down, left and up.
@ $99B0 label=Table_Directions
W $99B0,$08,$02
@ $99B8 label=SpriteCells_Pointer
W $99B8,$02 Points to the sprite cells which are being used.
@ $99BA label=Trashman_Sprites
W $99BA,$02 Points to the sprite definitions for Trashman.
@ $99BC label=Buffer_Cell
B $99BC,$08 The graphics for a cell are merged here.

g $99C4 Active Sub-Game Data
@ $99C4 label=ActiveSubGame_Data
D $99C4 A copy of the data for the active location, made by #R$908B:
. #TABLE(default,centre,centre)
. { =h Location | =h Data }
. { Paris | #R$AAAE }
. { Jerusalem | #R$B0CA }
. { Madrid | #R$B496 }
. { Munich | #R$BA76 }
. { Hong Kong | #R$C146 }
. { Moscow | #R$C753 }
. { Alice Springs | #R$C9DD }
. { Samoa | #R$D1E8 }
. { Benares | #R$D67D }
. { Chichen Itza | #R$DA90 }
. { New Orleans | #R$DE4C }
. { Kanyu | #R$E10B }
. { Sao Paulo | #R$E716 }
. TABLE#
W $99C4,$02 Tile map.
@ $99C6 label=ActiveSubGame_Tiles
W $99C6,$02 Tile graphics.
@ $99C8 label=ActiveSubGame_AttributeMap
W $99C8,$02 Attribute map.
@ $99CA label=ActiveSubGame_Palette
W $99CA,$02 Palette.
@ $99CC label=ActiveSubGame_HeaderAttribute
B $99CC,$01 Header and footer attribute. This also holds the border and the
. speaker bit.
@ $99CD label=ActiveSubGame_CollisionMap
W $99CD,$02 Collision map.
@ $99CF label=ActiveSubGame_RubbishSprite
W $99CF,$02 Rubbish sprite.
@ $99D1 label=ActiveSubGame_Handler
W $99D1,$02 Location handler.
@ $99D3 label=ActiveSubGame_Initialisation
W $99D3,$02 Pointer to initialisation routine.
@ $99D5 label=ActiveSubGame_StartPosition
W $99D5,$02 Trashman's starting position.
@ $99D7 label=ActiveSubGame_Greeting
W $99D7,$02 Message for bumping into someone.
@ $99D9 label=ActiveSubGame_RunningCosts
B $99D9,$02 Running costs (in BCD); #R$9634 works out the first byte.
@ $99DB label=ActiveSubGame_CashEarned
B $99DB,$02 Cash earned for each piece of rubbish (in BCD).
@ $99DD label=ActiveSubGame_PointsEarned
B $99DD,$03 Points earned for each piece of rubbish (in BCD).
@ $99E0 label=ActiveSubGame_Fine
B $99E0,$02 Fine for bumping into someone (in BCD).
@ $99E2 label=ActiveSubGame_RubbishTotal
B $99E2,$01 Number of pieces of rubbish.
@ $99E3 label=ActiveSubGame_ActiveCharacter
W $99E3,$02 The character which is being processed.
@ $99E5 label=ActiveSubGame_CharacterSprites
W $99E5,$02 Character sprites.
@ $99E7 label=ActiveSubGame_FallingRubbish
W $99E7,$02 Falling rubbish.
@ $99E9 label=ActiveSubGame_FallingRubbishSprites
W $99E9,$02 Falling rubbish sprites.
@ $99EB label=ActiveSubGame_FallingRubbishArea
W $99EB,$02 First position where falling rubbish can land.
@ $99ED label=ActiveSubGame_FallingRubbishDelay
B $99ED,$01 Mask for the random delay between falling rubbish.
@ $99EE label=ActiveSubGame_TrashmanAttribute
B $99EE,$01 Attribute for Trashman.
@ $99EF label=ActiveSubGame_TrashmanSpeed
B $99EF,$01 Number of frames between moves for Trashman.

g $99F0 Redraw List
@ $99F0 label=RedrawList
D $99F0 Holds the position of every cell which has changed since the last frame.
. Used by the routine at #R$953F.
W $99F0,$42,$02

b $9A32 Graphics: Trashman
@ $9A32 label=Graphics_Trashman
D $9A32 The sprite definitions for Trashman, followed by the tiles which they
. use.
N $9A32 Trashman standing, taking a step and bending down.
. #UDGTABLE(default,centre,centre,centre,centre)
. { =h Right | =h Down | =h Left | =h Up }
. { #UDGARRAY$01,$38($9B38-$9B48-$08)(trashman-1)
. | #UDGARRAY$01,$38($9B80-$9B90-$08)(trashman-2)
. | #UDGARRAY$01,$38($9BB8-$9BC8-$08)(trashman-3)
. | #UDGARRAY$01,$38($9C00-$9C10-$08)(trashman-4) }
. { #UDGARRAY$02,$38($9B50;$9B68;$9B58;$9B70;$9B60;$9B78)(trashman-5)
. | #UDGARRAY$01,$38($9B98-$9BB0-$08)(trashman-6)
. | #UDGARRAY$02,$38($9BD0;$9BE8;$9BD8;$9BF0;$9BE0;$9BF8)(trashman-7)
. | #UDGARRAY$01,$38($9C18-$9C30-$08)(trashman-8) }
. { #UDGARRAY$02,$38($9C38;$9C48;$9C40;$9C50)(trashman-9)
. | #UDGARRAY$01,$38($9C58-$9C60-$08)(trashman-10)
. | #UDGARRAY$02,$38($9C78;$9C88;$9C80;$9C90)(trashman-11)
. | #UDGARRAY$01,$38($9C68-$9C70-$08)(trashman-12) }
. UDGTABLE#
W $9A32,$02 Graphics address.
  $9A34,$02 Width and height.
W $9A36,$04,$02 Flags and priority address, and the offset.
L $9A32,$08,$0C,$02
N $9A92 The version which is only used in Munich.
. #UDGTABLE(default,centre,centre,centre,centre)
. { =h Right | =h Down | =h Left | =h Up }
. { #UDGARRAY$01,$38($9B38-$9B48-$08)(trashman-munich-1)
. | #UDGARRAY$01,$38($9B80-$9B90-$08)(trashman-munich-2)
. | #UDGARRAY$01,$38($9BB8-$9BC8-$08)(trashman-munich-3)
. | #UDGARRAY$01,$38($9C00-$9C10-$08)(trashman-munich-4) }
. { #UDGARRAY$02,$38($9B50;$9B68;$9B58;$9B70;$9B60;$9B78)(trashman-munich-5)
. | #UDGARRAY$01,$38($9B98-$9BB0-$08)(trashman-munich-6)
. | #UDGARRAY$02,$38($9BD0;$9BE8;$9BD8;$9BF0;$9BE0;$9BF8)(trashman-munich-7)
. | #UDGARRAY$01,$38($9C18-$9C30-$08)(trashman-munich-8) }
. { #UDGARRAY$02,$38($9C98;$9CB0;$9CA0;$9CB8;$9CA8;$9CC0)(trashman-munich-9)
. | #UDGARRAY$01,$38($9CC8-$9CD0-$08)(trashman-munich-10)
. | #UDGARRAY$02,$38($9CD8;$9CF0;$9CE0;$9CF8;$9CE8;$9D00)(trashman-munich-11)
. | #UDGARRAY$01,$38($9C00-$9C10-$08)(trashman-munich-12) }
. UDGTABLE#
@ $9A92 label=Trashman_Sprites_Munich
W $9A92,$02 Graphics address.
  $9A94,$02 Width and height.
W $9A96,$04,$02 Flags and priority address, and the offset.
L $9A92,$08,$0C,$02
N $9AF2 Flags and priorities.
  $9AF2,$46
N $9B38 Tiles.
  $9B38,$08 #UDG(#PC)
L $9B38,$08,$3A,$02

b $9D08 Graphics: Paris Character Tiles
@ $9D08 label=Graphics_Paris_CharacterTiles
D $9D08 Used in Paris, Chichen Itza and New Orleans.
N $9D08 The assembled sprites, from the definitions at #R$9F48.
. #UDGTABLE(default,centre,centre,centre,centre)
. { =h Right | =h Down | =h Left | =h Up }
. { #UDGARRAY$01,$38($9D08-$9D18-$08)(paris-character-1)
. | #UDGARRAY$01,$38($9D50-$9D60-$08)(paris-character-2)
. | #UDGARRAY$01,$38($9D88-$9D98-$08)(paris-character-3)
. | #UDGARRAY$01,$38($9DD0-$9DE0-$08)(paris-character-4) }
. { #UDGARRAY$02,$38($9D20;$9D38;$9D28;$9D40;$9D30;$9D48)(paris-character-5)
. | #UDGARRAY$01,$38($9D68-$9D80-$08)(paris-character-6)
. | #UDGARRAY$02,$38($9DA0;$9DB8;$9DA8;$9DC0;$9DB0;$9DC8)(paris-character-7)
. | #UDGARRAY$01,$38($9DE8-$9E00-$08)(paris-character-8) }
. UDGTABLE#
  $9D08,$08 #UDG(#PC)
L $9D08,$08,$20,$02

b $9E08 Graphics: Tourist Tiles
@ $9E08 label=Graphics_Tourist_Tiles
D $9E08 Used in Chichen Itza and in New Orleans.
N $9E08 The assembled sprites, from the definitions at #R$9F08.
. #UDGTABLE(default,centre,centre,centre,centre)
. { =h Right | =h Down | =h Left | =h Up }
. { #UDGARRAY$01,$38($9E08-$9E18-$08)(tourist-1)
. | #UDGARRAY$01,$38($9E50-$9E60-$08)(tourist-2)
. | #UDGARRAY$01,$38($9E88-$9E98-$08)(tourist-3)
. | #UDGARRAY$01,$38($9ED0-$9EE0-$08)(tourist-4) }
. { #UDGARRAY$02,$38($9E20;$9E38;$9E28;$9E40;$9E30;$9E48)(tourist-5)
. | #UDGARRAY$01,$38($9E68-$9E80-$08)(tourist-6)
. | #UDGARRAY$02,$38($9EA0;$9EB8;$9EA8;$9EC0;$9EB0;$9EC8)(tourist-7)
. | #UDGARRAY$01,$38($9EE8-$9F00-$08)(tourist-8) }
. UDGTABLE#
  $9E08,$08 #UDG(#PC)
L $9E08,$08,$20,$02

b $9F08 Tourist Sprites
@ $9F08 label=Tourist_Sprites
D $9F08 The sprite definitions for the tourists in Chichen Itza and New
. Orleans. The tiles are at #R$9E08.
W $9F08,$02 Graphics address.
  $9F0A,$02 Width and height.
W $9F0C,$04,$02 Flags and priority address, and the offset.
L $9F08,$08,$08

b $9F48 Paris Character Sprites
@ $9F48 label=Paris_CharacterSprites
D $9F48 The sprite definitions for the characters in Paris, which also appear in
. Chichen Itza and New Orleans. The tiles are at #R$9D08.
W $9F48,$02 Graphics address.
  $9F4A,$02 Width and height.
W $9F4C,$04,$02 Flags and priority address, and the offset.
L $9F48,$08,$08

b $9F88 Munich Character Sprites
@ $9F88 label=Munich_CharacterSprites
D $9F88 The sprite definitions for the waitresses in Munich. The tiles are at
. #R$A139.
W $9F88,$02 Graphics address.
  $9F8A,$02 Width and height.
W $9F8C,$04,$02 Flags and priority address, and the offset.
L $9F88,$08,$0C

b $9FE8 Moscow Character Sprites
@ $9FE8 label=Moscow_CharacterSprites
D $9FE8 The sprite definitions for the characters in Moscow. The tiles are at
. #R$A039.
W $9FE8,$02 Graphics address.
  $9FEA,$02 Width and height.
W $9FEC,$04,$02 Flags and priority address, and the offset.
L $9FE8,$08,$08

b $A028 Character Flags And Priorities
@ $A028 label=Character_FlagsAndPriorities
D $A028 Shared by the characters in several of the locations.
  $A028,$11

b $A039 Graphics: Moscow Character Tiles
@ $A039 label=Graphics_Moscow_CharacterTiles
D $A039 The tiles for the characters in Moscow.
N $A039 The assembled sprites, from the definitions at #R$9FE8.
. #UDGTABLE(default,centre,centre,centre,centre)
. { =h Right | =h Down | =h Left | =h Up }
. { #UDGARRAY$01,$38($A039-$A049-$08)(moscow-character-1)
. | #UDGARRAY$01,$38($A081-$A091-$08)(moscow-character-2)
. | #UDGARRAY$01,$38($A0B9-$A0C9-$08)(moscow-character-3)
. | #UDGARRAY$01,$38($A101-$A111-$08)(moscow-character-4) }
. { #UDGARRAY$02,$38($A051;$A069;$A059;$A071;$A061;$A079)(moscow-character-5)
. | #UDGARRAY$01,$38($A099-$A0B1-$08)(moscow-character-6)
. | #UDGARRAY$02,$38($A0D1;$A0E9;$A0D9;$A0F1;$A0E1;$A0F9)(moscow-character-7)
. | #UDGARRAY$01,$38($A119-$A131-$08)(moscow-character-8) }
. UDGTABLE#
  $A039,$08 #UDG(#PC)
L $A039,$08,$20,$02

b $A139 Graphics: Munich Character Tiles
@ $A139 label=Graphics_Munich_CharacterTiles
D $A139 The tiles for the waitresses in Munich.
N $A139 The assembled sprites, from the definitions at #R$9F88.
. #UDGTABLE(default,centre,centre,centre,centre)
. { =h Right | =h Down | =h Left | =h Up }
. { #UDGARRAY$02,$38($A139;$A151;$A141;$A159;$A149;$A161)(munich-character-1)
. | #UDGARRAY$01,$38($A1C9-$A1D9-$08)(munich-character-2)
. | #UDGARRAY$02,$38($A215;$A22D;$A21D;$A235;$A225;$A23D)(munich-character-3)
. | #UDGARRAY$01,$38($A2A5-$A2B5-$08)(munich-character-4) }
. { #UDGARRAY$02,$38($A169;$A181;$A171;$A189;$A179;$A191)(munich-character-5)
. | #UDGARRAY$01,$38($A1E1-$A1F9-$08)(munich-character-6)
. | #UDGARRAY$02,$38($A245;$A25D;$A24D;$A265;$A255;$A26D)(munich-character-7)
. | #UDGARRAY$01,$38($A2BD-$A2D5-$08)(munich-character-8) }
. { #UDGARRAY$02,$38($A199;$A1B1;$A1A1;$A1B9;$A1A9;$A1C1)(munich-character-9)
. | #UDGARRAY$01,$38($A1FD-$A20D-$08)(munich-character-10)
. | #UDGARRAY$02,$38($A275;$A28D;$A27D;$A295;$A285;$A29D)(munich-character-11)
. | #UDGARRAY$01,$38($A2DD-$A2ED-$08)(munich-character-12) }
. UDGTABLE#
  $A139,$08 #UDG(#PC)
L $A139,$08,$18,$02
  $A1F9,$04
  $A1FD,$08 #UDG(#PC)
L $A1FD,$08,$1F

b $A2F5 Munich Character Flags And Priorities
@ $A2F5 label=Munich_CharacterFlagsAndPriorities
D $A2F5 Used by the sprite definitions at #R$9F88.
  $A2F5,$14

b $A309 Graphics: Hong Kong Characters
@ $A309 label=Graphics_HongKong_Characters
D $A309 Used in Hong Kong, Chichen Itza and New Orleans.
N $A309 The assembled sprites.
. #UDGTABLE(default,centre,centre,centre,centre)
. { =h Right | =h Down | =h Left | =h Up }
. { #UDGARRAY$01,$38($A349-$A359-$08)(hong-kong-character-1)
. | #UDGARRAY$01,$38($A391-$A3A1-$08)(hong-kong-character-2)
. | #UDGARRAY$01,$38($A3C9-$A3D9-$08)(hong-kong-character-3)
. | #UDGARRAY$01,$38($A411-$A421-$08)(hong-kong-character-4) }
. { #UDGARRAY$02,$38($A361;$A379;$A369;$A381;$A371;$A389)(hong-5)
. | #UDGARRAY$01,$38($A3A9-$A3C1-$08)(hong-kong-character-6)
. | #UDGARRAY$02,$38($A3E1;$A3F9;$A3E9;$A401;$A3F1;$A409)(hong-7)
. | #UDGARRAY$01,$38($A429-$A441-$08)(hong-kong-character-8) }
. UDGTABLE#
W $A309,$02 Graphics address.
  $A30B,$02 Width and height.
W $A30D,$04,$02 Flags and priority address, and the offset.
L $A309,$08,$08,$02
N $A349 Tiles.
  $A349,$08 #UDG(#PC)
L $A349,$08,$20,$02

b $A449 Graphics: Kanyu Characters
@ $A449 label=Graphics_Kanyu_Characters
D $A449 The sprite definitions for the character in Kanyu, followed by the tiles
. which they use.
N $A449 The assembled sprites.
. #UDGTABLE(default,centre,centre,centre,centre)
. { =h Right | =h Down | =h Left | =h Up }
. { #UDGARRAY$01,$38($A489-$A499-$08)(kanyu-character-1)
. | #UDGARRAY$01,$38($A4D1-$A4E1-$08)(kanyu-character-2)
. | #UDGARRAY$01,$38($A509-$A519-$08)(kanyu-character-3)
. | #UDGARRAY$01,$38($A551-$A561-$08)(kanyu-character-4) }
. { #UDGARRAY$02,$38($A4A1;$A4B9;$A4A9;$A4C1;$A4B1;$A4C9)(kanyu-character-5)
. | #UDGARRAY$01,$38($A4E9-$A501-$08)(kanyu-character-6)
. | #UDGARRAY$02,$38($A521;$A539;$A529;$A541;$A531;$A549)(kanyu-character-7)
. | #UDGARRAY$01,$38($A569-$A581-$08)(kanyu-character-8) }
. UDGTABLE#
W $A449,$02 Graphics address.
  $A44B,$02 Width and height.
W $A44D,$04,$02 Flags and priority address, and the offset.
L $A449,$08,$08,$02
N $A489 Tiles.
  $A489,$08 #UDG(#PC)
L $A489,$08,$20,$02

b $A589 Graphics: Jerusalem And Chichen Itza Characters
@ $A589 label=Graphics_JerusalemAndChichenItza_Characters
D $A589 Used in Jerusalem, Chichen Itza and New Orleans.
N $A589 The assembled sprites.
. #UDGTABLE(default,centre,centre,centre,centre)
. { =h Right | =h Down | =h Left | =h Up }
. { #UDGARRAY$02,$38($A5EF;$A607;$A5F7;$A60F;$A5FF;$A617)(jerusalem-1)
. | #UDGARRAY$01,$38($A64F-$A65F-$08)(jerusalem-character-2)
. | #UDGARRAY$02,$38($A687;$A69F;$A68F;$A6A7;$A697;$A6AF)(jerusalem-3)
. | #UDGARRAY$01,$38($A6E7-$A6F7-$08)(jerusalem-character-4) }
. { #UDGARRAY$02,$38($A61F;$A637;$A627;$A63F;$A62F;$A647)(jerusalem-5)
. | #UDGARRAY$01,$38($A667-$A67F-$08)(jerusalem-character-6)
. | #UDGARRAY$02,$38($A6B7;$A6CF;$A6BF;$A6D7;$A6C7;$A6DF)(jerusalem-7)
. | #UDGARRAY$01,$38($A6FF-$A717-$08)(jerusalem-character-8) }
. UDGTABLE#
W $A589,$02 Graphics address.
  $A58B,$02 Width and height.
W $A58D,$04,$02 Flags and priority address, and the offset.
L $A589,$08,$08,$02
N $A5C9 Flags and priorities.
  $A5C9,$26
N $A5EF Tiles.
  $A5EF,$08 #UDG(#PC)
L $A5EF,$08,$26,$02

b $A71F Graphics: Benares Characters
@ $A71F label=Graphics_Benares_Characters
D $A71F The sprite definitions for the bathers in Benares, followed by the tiles
. which they use.
N $A71F The assembled sprites.
. #UDGTABLE(default,centre,centre,centre,centre)
. { =h Right | =h Down | =h Left | =h Up }
. { #UDGARRAY$01,$38($A767-$A777-$08)(benares-character-1)
. | #UDGARRAY$01,$38($A7AF-$A7BF-$08)(benares-character-2)
. | #UDGARRAY$01,$38($A7E7-$A7F7-$08)(benares-character-3)
. | #UDGARRAY$01,$38($A82F-$A83F-$08)(benares-character-4) }
. { #UDGARRAY$02,$38($A77F;$A797;$A787;$A79F;$A78F;$A7A7)(benares-character-5)
. | #UDGARRAY$01,$38($A7C7-$A7DF-$08)(benares-character-6)
. | #UDGARRAY$02,$38($A7FF;$A817;$A807;$A81F;$A80F;$A827)(benares-character-7)
. | #UDGARRAY$01,$38($A847-$A85F-$08)(benares-character-8) }
. { =h,c4 Getting Dressed Or Undressed }
. { =c4 #UDGARRAY$01,$38($A867-$A877-$08)(benares-character-9) }
. UDGTABLE#
W $A71F,$02 Graphics address.
  $A721,$02 Width and height.
W $A723,$04,$02 Flags and priority address, and the offset.
L $A71F,$08,$09,$02
N $A767 Tiles.
  $A767,$08 #UDG(#PC)
L $A767,$08,$23,$02

b $A87F Graphics: New Orleans Characters
@ $A87F label=Graphics_NewOrleans_Characters
D $A87F The sprite definitions for the musicians in New Orleans, followed by the
. tiles which they use.
N $A87F The assembled sprites.
. #UDGTABLE(default,centre,centre,centre,centre)
. { =h Right | =h Down | =h Left | =h Up }
. { #UDGARRAY$02,$38($A8C8;$A8E0;$A8D0;$A8E8;$A8D8;$A8F0)(orleans-character-1)
. | #UDGARRAY$02,$38($A928;$A940;$A930;$A948;$A938;$A950)(orleans-character-2)
. | #UDGARRAY$02,$38($A988;$A9A0;$A990;$A9A8;$A998;$A9B0)(orleans-character-3)
. | #UDGARRAY$02,$38($A9E8;$AA00;$A9F0;$AA08;$A9F8;$AA10)(orleans-character-4) }
. { #UDGARRAY$02,$38($A8F8;$A910;$A900;$A918;$A908;$A920)(orleans-character-5)
. | #UDGARRAY$02,$38($A958;$A970;$A960;$A978;$A968;$A980)(orleans-character-6)
. | #UDGARRAY$02,$38($A9B8;$A9D0;$A9C0;$A9D8;$A9C8;$A9E0)(orleans-character-7)
. | #UDGARRAY$02,$38($AA18;$AA30;$AA20;$AA38;$AA28;$AA40)(orleans-character-8) }
. UDGTABLE#
W $A87F,$02 Graphics address.
  $A881,$02 Width and height.
W $A883,$04,$02 Flags and priority address, and the offset.
L $A87F,$08,$08,$02
N $A8BF Flags and priorities.
  $A8BF,$09
N $A8C8 Tiles.
  $A8C8,$08 #UDG(#PC)
L $A8C8,$08,$30,$02

b $AA48 Graphics: Hong Kong And New Orleans Rubbish
@ $AA48 label=Graphics_HongKongAndNewOrleans_Rubbish
D $AA48 The rubbish for the Hong Kong and New Orleans sub-games. Only New
. Orleans uses the falling version.
N $AA48 The version for falling rubbish is two cells tall, so that it can be
. scrolled down.
W $AA48,$02 Graphics address.
  $AA4A,$02 Width and height.
W $AA4C,$04,$02 Flags and priority address, and the offset.
  $AA50,$08 #UDG(#PC)
  $AA58,$08 #UDGARRAY$01,$38($AA58)(rubbish-hong-kong)
  $AA60,$08 #UDG(#PC)
  $AA68,$02 Flags and priorities.
N $AA6A The version for rubbish on the ground is a single cell.
@ $AA6A label=HongKong_RubbishSprite
W $AA6A,$02 Graphics address.
  $AA6C,$02 Width and height.
W $AA6E,$04,$02 Flags and priority address, and the offset.
  $AA72,$01 Flags and priority.

b $AA73 Graphics: Jerusalem, Moscow And Chichen Itza Rubbish
@ $AA73 label=Graphics_JerusalemMoscowAndChichenItza_Rubbish
D $AA73 The rubbish for the Jerusalem, Moscow and Chichen Itza sub-games. Only
. Moscow uses the falling version.
N $AA73 The version for falling rubbish is two cells tall, so that it can be
. scrolled down.
W $AA73,$02 Graphics address.
  $AA75,$02 Width and height.
W $AA77,$04,$02 Flags and priority address, and the offset.
  $AA7B,$02 Flags and priorities.
N $AA7D The version for rubbish on the ground is a single cell.
@ $AA7D label=Jerusalem_RubbishSprite
W $AA7D,$02 Graphics address.
  $AA7F,$02 Width and height.
W $AA81,$04,$02 Flags and priority address, and the offset.
  $AA85,$01 Flags and priority.
  $AA86,$08 #UDG(#PC)
  $AA8E,$08 #UDGARRAY$01,$38($AA8E)(rubbish-jerusalem)
  $AA96,$08 #UDG(#PC)

b $AA9E Graphics: Benares Rubbish
@ $AA9E label=Graphics_Benares_Rubbish
D $AA9E The rubbish for the Benares sub-game.
W $AA9E,$02 Graphics address.
  $AAA0,$02 Width and height.
W $AAA2,$04,$02 Flags and priority address, and the offset.
  $AAA6,$08 #UDGARRAY$01,$38($AAA6)(rubbish-benares)

b $AAAE Sub-Game Data: Paris
@ $AAAE label=Paris_Data
D $AAAE The settings for the Paris sub-game. Copied by #R$908B.
N $AAAE #PUSHS #UDGTABLE { #LOCATION($8EB2)(paris) } UDGTABLE# #POPS
W $AAAE,$02 Tile map: #R$B031.
W $AAB0,$02 Tile graphics: #R$AF29.
W $AAB2,$02 Attribute map: #R$AFB2.
W $AAB4,$02 Palette: #R$AFA9.
  $AAB6,$01 Header and footer attribute: #COLOUR(#PEEK(#PC)).
W $AAB7,$02 Collision map: #R$AEF3.
W $AAB9,$02 Rubbish sprite.
@ $AABB label=Paris_SubGame
W $AABB,$02 Location subgame routine.
@ $AABD label=Paris_SetUp
W $AABD,$02 Initialisation routine.
W $AABF,$02 Trashman's starting position.
W $AAC1,$02 Message for bumping into someone.
  $AAC3,$02 Running costs (in BCD).
  $AAC5,$02 Cash earned for each piece of rubbish (in BCD).
  $AAC7,$03 Points earned for each piece of rubbish (in BCD).
  $AACA,$02 Fine for bumping into someone (in BCD).
  $AACC,$01 Number of pieces of rubbish.
W $AACD,$02 First character.
W $AACF,$02 Character sprites.
W $AAD1,$02 Falling rubbish (not used).
W $AAD3,$02 Falling rubbish sprites (not used).
W $AAD5,$02 First position where falling rubbish can land (not used).
  $AAD7,$01 Mask for the random delay between falling rubbish.
  $AAD8,$01 Attribute for Trashman.
  $AAD9,$01 Number of frames between moves for Trashman.

c $AADA Initialise: Paris
@ $AADA label=Initialise_Paris
D $AADA Sets up the Paris sub-game.
  $AADA,$0D Clear the #N($0150,$04,$04) bytes from #R$5EB0 onwards.
N $AAE7 Mark the cells where the characters are allowed to drop rubbish.
  $AAE7,$03 Point #REGhl at the bitmap of these cells: #R$AEAB.
  $AAEA,$03 Call #R$B0AE.
N $AAED Draw the scenery.
  $AAED,$04 Point #REGix at the list of scenery: #R$ADAB.
  $AAF1,$07 Write #R$7240 to *#R$99B8.
  $AAF8,$02 Set a counter in #REGb for #N$09 sprites.
  $AAFA,$07 Write the length of each sprite (#N($0060,$04,$04) bytes) to
. *#R$926E.
  $AB01,$03 Call #R$9226.
  $AB04,$07 Write the length of each sprite (#N($0020,$04,$04) bytes) to
. *#R$926E.
  $AB0B,$02 Set a counter in #REGb for #N$12 more sprites.
  $AB0D,$03 Call #R$9226.
N $AB10 Start from the first entry in the rubbish list.
  $AB10,$06 Write #R$7E00 to *#R$7239.
  $AB16,$01 Return.

c $AB17 Handler: Paris
@ $AB17 label=Handler_Paris
D $AB17 Moves one piece of rubbish, then one of the characters.
  $AB17,$03 Call #R$AC1B.
  $AB1A,$06 Return if *#R$7207 is zero.
N $AB20 Move to the next character, going back to the start after the last one.
  $AB20,$07 Point #REGhl at the character #N($0038,$04,$04) bytes after
. *#R$99E3.
  $AB27,$05 Jump to #R$AB2F if this isn't past the last character.
  $AB2C,$03 Go back to the first character: #R$5EB0.
N $AB2F Make this the active character, then see what it's doing.
@ $AB2F label=Paris_Character_Select
  $AB2F,$03 Write #REGhl to *#R$99E3.
  $AB32,$05 Jump to #R$ABE5 if this character isn't in use.
  $AB37,$03 Call #R$9439.
  $AB3A,$04 Point #REGix at the active character, using *#R$99E3.
  $AB3E,$07 Jump to #R$AB5B if the character is walking.
N $AB45 The character has stopped, ready to drop some rubbish.
  $AB45,$07 Decrease the delay by one, and return if it hasn't finished yet.
  $AB4C,$06 Write #R$AD53 to *#R$ACFA.
  $AB52,$03 Call #R$994D.
  $AB55,$05 Set the character's state back to "walking".
  $AB5A,$01 Return.
N $AB5B The character is walking. Finish the step it was taking.
@ $AB5B label=Paris_Character_Walk
  $AB5B,$06 Jump to #R$AB78 if the character isn't in the middle of a step.
  $AB61,$04 Finish the step.
  $AB65,$06 Fetch the position of the character.
  $AB6B,$03 Call #R$9604.
  $AB6E,$03 Jump to #R$9926 if the character is still inside the playarea.
  $AB71,$04 Mark the character as no longer being in use.
  $AB75,$03 Jump to #R$9942.
N $AB78 The character might stop and drop some rubbish.
@ $AB78 label=Paris_Character_Decide
  $AB78,$07 Jump to #R$ABA9 if *#R$99AB has reached the maximum of #N$50.
  $AB7F,$07 Jump to #R$ABA9 if *#R$99AC is zero.
  $AB86,$03 Fetch the flags from one of the character's sprite cells, which
. include the flags of the cell behind it.
  $AB89,$02,b$01 Keep only bits 4 and 7.
  $AB8B,$04 Jump to #R$ABA9 unless this is one of the marked cells and there is
. no rubbish here already.
  $AB8F,$03 Call #R$9619.
  $AB92,$02,b$01 Keep only bits 0-3 (a random delay).
  $AB94,$02,b$01 Set bits 4 and 7, to show that the character has stopped.
  $AB96,$07 Write this to the character's state.
  $AB9D,$01 Return.
N $AB9E Something is in the way. Was it Trashman?
@ $AB9E label=Paris_Character_Blocked
  $AB9E,$02,b$01 Keep only bit 6.
  $ABA0,$02 Jump to #R$ABB0 if it wasn't Trashman.
  $ABA2,$05 Set bit 4 ("Bumped into a character") of *#R$7200.
  $ABA7,$02 Jump to #R$ABB0.
N $ABA9 Carry on in the same direction, unless it is time to turn.
@ $ABA9 label=Paris_Character_Continue
  $ABA9,$07 Jump to #R$ABC8 if the delay is not zero.
N $ABB0 Choose a random direction, and how long to walk in it for.
@ $ABB0 label=Paris_Character_Turn
  $ABB0,$03 Call #R$9619.
  $ABB3,$01 Store the random number in #REGc.
  $ABB4,$02,b$01 Keep only bits 3-4 (the direction).
  $ABB6,$07 Write the direction to the character's frame.
  $ABBD,$01 Fetch the random number again.
  $ABBE,$02,b$01 Keep only bits 0-2.
  $ABC0,$05 Write this plus #N$08 to the character's delay.
  $ABC5,$03 Jump to #R$9926.
N $ABC8 Take a step forward, if there is nothing in the way.
@ $ABC8 label=Paris_Character_Step
  $ABC8,$03 Decrease the delay by one.
  $ABCB,$06 Fetch the position of the character.
  $ABD1,$03 Call #R$9375.
  $ABD4,$02,b$01 Keep only bits 1 and 5-6.
  $ABD6,$02 Jump to #R$AB9E if something is in the way.
  $ABD8,$06 Write the new position to the character.
  $ABDE,$04 Set the "taking a step" bit in the character's frame.
  $ABE2,$03 Jump to #R$9926.
N $ABE5 This character isn't in use, so bring it in from the edge of a random
. row.
@ $ABE5 label=Paris_Character_Enter
  $ABE5,$03 Call #R$9439.
  $ABE8,$03 Call #R$9619.
  $ABEB,$02,b$01 Keep only bits 4-7.
  $ABED,$05 Multiply this by #N($04), to give the offset of a random row.
  $ABF2,$04 Add it to #R$78FE, the rightmost column of the first row.
  $ABF6,$02 Set the direction to left.
  $ABF8,$04 Point #REGix at the active character, using *#R$99E3.
  $ABFC,$03 Call #R$9378.
  $ABFF,$02,b$01 Keep only bits 1 and 5-6.
  $AC01,$01 Return if something is in the way.
  $AC02,$03 Fetch the random number from *#R$99A5.
  $AC05,$02,b$01 Keep only bits 0-3.
  $AC07,$03 Write this to the character's delay.
  $AC0A,$04 Set the character's state to "walking".
  $AC0E,$06 Write the position to the character.
  $AC14,$04 Set the character's frame to facing left and taking a step.
  $AC18,$03 Jump to #R$9929.
N $AC1B Handle the rubbish, which can move by itself in Paris. One entry in the
. rubbish list is checked each time.
@ $AC1B label=Handler_Paris_Rubbish
  $AC1B,$07 Jump to #R$AC35 if the entry at *#R$7239 is in use.
N $AC22 Move to the next entry in the list, going back to the start after the
. last one.
@ $AC22 label=Paris_Rubbish_Next
  $AC22,$07 Point #REGhl at the entry #N($000A,$04,$04) bytes after *#R$7239.
  $AC29,$02 Set #REGa to #N($80), the high byte of the address after the list.
N $AC2B Has the pointer gone past the end of the list?
@ $AC2B label=Paris_Rubbish_Select
  $AC2B,$01 Compare this with the high byte of the pointer.
  $AC2C,$03 Write the pointer to *#R$7239.
  $AC2F,$01 Return if this isn't past the end of the list.
  $AC30,$03 Go back to the start of the list: #R$7E00.
  $AC33,$02 Jump to #R$AC2B.
N $AC35 This piece of rubbish is in use. Is it already moving?
@ $AC35 label=Paris_Rubbish_Active
  $AC35,$04 Jump to #R$AC5B if so.
N $AC39 It might start to move, in a random direction.
  $AC39,$03 Call #R$9619.
  $AC3C,$04 Jump to #R$AC22 if the random number is lower than #N$96.
  $AC40,$02,b$01 Keep only bits 2-3 (the direction).
  $AC42,$01 Store the direction in #REGe.
  $AC43,$01 Rotate the direction into bits 3-4.
  $AC44,$04 Point #REGix at this piece of rubbish, using *#R$7239.
  $AC48,$06 Fetch the position of the rubbish.
  $AC4E,$03 Call #R$9378.
  $AC51,$02,b$01 Keep only bits 0 and 4 (solid scenery, and rubbish).
  $AC53,$02 Jump to #R$AC22 if something is in the way.
  $AC55,$01 Fetch the direction again.
  $AC56,$02,b$01 Set bits 0-1, for being in use and moving.
  $AC58,$03 Write this to the state of the rubbish.
N $AC5B Erase it, then move on to its next step.
@ $AC5B label=Paris_Rubbish_Move
  $AC5B,$04 Point #REGix at this piece of rubbish, using *#R$7239.
  $AC5F,$06 Fetch the position of the rubbish.
  $AC65,$03 Call #R$93E9.
  $AC68,$07 Fetch the state of the rubbish.
  $AC6F,$02 Move to the next step, which is held in bits 4-6.
  $AC71,$04 Jump to #R$AC7F unless all of the steps are done.
  $AC75,$02,b$01 Keep only bits 0 and 2-3, as it isn't moving any more.
  $AC77,$03 Write this to the state of the rubbish.
  $AC7A,$03 Call #R$ACBA.
  $AC7D,$02 Jump to #R$AC22.
N $AC7F Set up the graphic for this step.
@ $AC7F label=Paris_Rubbish_Step
  $AC7F,$03 Write the new state to the rubbish.
  $AC82,$03 Call #R$ACCA.
  $AC85,$06 Fetch the distance to move, with the low byte in #REGa and the high
. byte in #REGd.
  $AC8B,$04 Point #REGix at this piece of rubbish, using *#R$7239.
  $AC8F,$04 Jump to #R$ACC1 if the rubbish stays in the same cell.
  $AC93,$01 Store the low byte of the distance in #REGe.
  $AC94,$06 Fetch the position of the rubbish.
  $AC9A,$01 Add the distance to the position.
  $AC9B,$04 Fetch the flags of the topmost item in this cell.
  $AC9F,$01 Move back to the start of the table entry.
  $ACA0,$02,b$01 Keep only bits 0 and 4 (solid scenery, and rubbish).
  $ACA2,$02 Jump to #R$ACAD if something is in the way.
  $ACA4,$06 Write the new position to the rubbish.
  $ACAA,$03 Jump to #R$97A7.
N $ACAD Something is in the way, so skip to the last step.
@ $ACAD label=Paris_Rubbish_Blocked
  $ACAD,$03 Fetch the state of the rubbish.
  $ACB0,$02,b$01 Keep only bits 0-3.
  $ACB2,$02,b$01 Set bit 6 (the last step).
  $ACB4,$03 Write this to the state of the rubbish.
  $ACB7,$03 Jump to #R$ACBA.
N $ACBA Draw the rubbish without changing its position.
@ $ACBA label=Paris_Rubbish_Draw
  $ACBA,$03 Call #R$ACCA.
  $ACBD,$04 Point #REGix at this piece of rubbish, using *#R$7239.
N $ACC1 The position is needed to add the rubbish back to the playarea.
@ $ACC1 label=Paris_Rubbish_Draw_SamePosition
  $ACC1,$06 Fetch the position of the rubbish.
  $ACC7,$03 Jump to #R$97A7.
N $ACCA Fetch the graphic for this step, and request the sound which goes with
. it.
@ $ACCA label=Paris_Rubbish_SetGraphic
  $ACCA,$02,b$01 Keep only bits 2-6 (the direction and the step).
  $ACCC,$09 Point #REGix at the entry for this in #R$AD03.
  $ACD5,$06 Fetch the graphics address.
  $ACDB,$04 Write it to *#R$ACFA.
N $ACDF The tones get higher as the rubbish moves.
  $ACDF,$02,b$01 Keep only bits 5-6 of the step.
  $ACE1,$02 Start with tone #N$01 (the lowest pitch).
  $ACE3,$02 Jump to #R$ACF3 if they're both zero.
  $ACE5,$02 Is this the second or the third step?
  $ACE7,$02 Use tone #N$02.
  $ACE9,$02 Jump to #R$ACF3 if so.
  $ACEB,$02 Is this the last step?
  $ACED,$02 Use tone #N$03.
  $ACEF,$02 Jump to #R$ACF3 if so.
  $ACF1,$02 Use tone #N$04 (the highest pitch).
N $ACF3 #HTML(#AUDIO0(moving-rubbish.wav)(#INCLUDE(MovingRubbish)))
@ $ACF3 label=Paris_Rubbish_RequestSound
  $ACF3,$06 Add this tone to the sound requests at *#R$EFFF.
  $ACF9,$01 Return.

b $ACFA Paris Rubbish Sprite
@ $ACFA label=Paris_RubbishSprite
D $ACFA The sprite definition for the rubbish in Paris, which moves around by
. itself. The tiles are at #R$AD53.
W $ACFA,$02 Graphics address; changed by #R$AB17 as the rubbish moves.
  $ACFC,$02 Width and height.
W $ACFE,$04,$02 Flags and priority address, and the offset.
  $AD02,$01 Flags and priority.

b $AD03 Paris Rubbish Animation
@ $AD03 label=Paris_RubbishAnimation
D $AD03 Five steps for each of the four directions; right, down, left and up.
W $AD03,$02 Graphics address.
W $AD05,$02 Distance to move.
L $AD03,$04,$14

b $AD53 Graphics: Paris Rubbish
@ $AD53 label=Graphics_Paris_Rubbish
D $AD53 One tile for each step of the rubbish as it moves, in the order given by
. the table at #R$AD03.
  $AD53,$08 #UDG(#PC)
L $AD53,$08,$0B

b $ADAB Paris Scenery
@ $ADAB label=Paris_Scenery
D $ADAB The scenery sprites, drawn by #R$9226.
W $ADAB,$04,$02 Sprite definition and position.
  $ADAF,$01 #COLOUR(#PEEK(#PC)).
L $ADAB,$05,$1B

b $AE32 Paris Scenery Sprites
@ $AE32 label=Paris_ScenerySprites
D $AE32 The sprite definitions for the scenery at #R$ADAB. Most of the tiles are
. at #R$AE4A.
W $AE32,$02 Graphics address.
  $AE34,$02 Width and height.
W $AE36,$04,$02 Flags and priority address, and the offset.
L $AE32,$08,$03

b $AE4A Graphics: Paris Scenery Tiles
@ $AE4A label=Graphics_Paris_SceneryTiles
D $AE4A The tiles for the scenery in Paris. The first picture uses the tiles at
. #R$AF29 instead.
N $AE4A #UDGTABLE(default,centre,centre,centre)
. { #UDGARRAY$04,$38($AF29-$AF71-$18;$AF31-$AF79-$18;$AF39-$AF81-$18)(paris-01)
. | #UDGARRAY$02,$38($AE4A;$AE5A;$AE52;$AE62)(paris-02)
. | #UDGARRAY$02,$38($AE6A;$AE7A;$AE72;$AE82)(paris-03) }
. UDGTABLE#
  $AE4A,$08 #UDG(#PC)
L $AE4A,$08,$08,$02

b $AE8A Paris Scenery Flags And Priorities
@ $AE8A label=Paris_SceneryFlagsAndPriorities
D $AE8A Used by the sprite definitions at #R$AE32.
  $AE8A,$10

t $AE9A Messaging: Paris Greeting
@ $AE9A label=Messaging_Paris_Greeting
D $AE9A Displayed for a short while in the Paris sub-game, by #R$9634.
  $AE9A,$11,$10:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(greeting-paris)

b $AEAB Paris Cell Flags
@ $AEAB label=Paris_CellFlags
D $AEAB One bit for each cell of the playarea, in #N$12 rows of #N$20. Unpacked
. by #R$B0AE.
  $AEAB,$48,b$04

b $AEF3 Paris Collision Map
@ $AEF3 label=Paris_CollisionMap
D $AEF3 Unpacked by #R$9194.
  $AEF3,$35,$08
  $AF28,$01 Terminator.

b $AF29 Graphics: Paris Tiles
@ $AF29 label=Graphics_Paris_Tiles
D $AF29 The tiles which the map at #R$B031 is made from.
  $AF29,$08 #UDG(#PC)
L $AF29,$08,$10

b $AFA9 Paris Palette
@ $AFA9 label=Paris_Palette
D $AFA9 The attributes used by #R$AFB2.
  $AFA9,$01 #COLOUR(#PEEK(#PC)).
L $AFA9,$01,$09

b $AFB2 Paris Attribute Map
@ $AFB2 label=Paris_AttributeMap
D $AFB2 Unpacked by #R$90FC.
  $AFB2,$7E,$08
  $B030,$01 Terminator.

b $B031 Paris Tile Map
@ $B031 label=Paris_TileMap
D $B031 Unpacked by #R$90A2.
  $B031,$7C,$08
  $B0AD,$01 Terminator.

c $B0AE Set Cell Flags
@ $B0AE label=Set_CellFlags
D $B0AE Sets bit 7 of the flags for some of the cells in the playarea.
R $B0AE HL Pointer to a bitmap, with one bit for each cell
  $B0AE,$02 Set a counter in #REGc for the #N$48 bytes in the bitmap.
  $B0B0,$04 Point #REGix at the first playarea cell: #R$6240.
  $B0B4,$03 Each cell is #N($0006,$04,$04) bytes long.
N $B0B7 Each byte of the bitmap covers eight cells.
@ $B0B7 label=Set_CellFlags_Byte
  $B0B7,$02 Set a counter in #REGb for the #N$08 cells in each byte.
  $B0B9,$01 Fetch the next byte of the bitmap.
N $B0BA Each bit is for one cell, going from left to right.
@ $B0BA label=Set_CellFlags_Loop
  $B0BA,$01 Rotate the next bit into the carry flag.
  $B0BB,$02 Jump to #R$B0C1 if this cell shouldn't be marked.
  $B0BD,$04 Set bit 7 of the cell's flags.
N $B0C1 A cell which has a clear bit comes straight here, so its flags are left
. alone.
@ $B0C1 label=Set_CellFlags_Next
  $B0C1,$02 Move to the next cell.
  $B0C3,$02 Decrease the cell counter by one and loop back to #R$B0BA until it
. is zero.
  $B0C5,$01 Move to the next byte of the bitmap.
  $B0C6,$03 Decrease the byte counter by one and jump back to #R$B0B7 until it
. is zero.
  $B0C9,$01 Return.

b $B0CA Sub-Game Data: Jerusalem
@ $B0CA label=Jerusalem_Data
D $B0CA The settings for the Jerusalem sub-game. Copied by #R$908B.
N $B0CA #PUSHS #UDGTABLE { #LOCATION($8EF9)(jerusalem) } UDGTABLE# #POPS
W $B0CA,$02 Tile map: #R$B28F.
W $B0CC,$02 Tile graphics: #R$B416.
W $B0CE,$02 Attribute map: #R$B3A9.
W $B0D0,$02 Palette: #R$B408.
  $B0D2,$01 Header and footer attribute: #COLOUR(#PEEK(#PC)).
W $B0D3,$02 Collision map: #R$B3F2.
W $B0D5,$02 Rubbish sprite.
@ $B0D7 label=Jerusalem_SubGame
W $B0D7,$02 Location subgame routine.
@ $B0D9 label=Jerusalem_SetUp
W $B0D9,$02 Initialisation routine.
W $B0DB,$02 Trashman's starting position.
W $B0DD,$02 Message for bumping into someone.
  $B0DF,$02 Running costs (in BCD).
  $B0E1,$02 Cash earned for each piece of rubbish (in BCD).
  $B0E3,$03 Points earned for each piece of rubbish (in BCD).
  $B0E6,$02 Fine for bumping into someone (in BCD).
  $B0E8,$01 Number of pieces of rubbish.
W $B0E9,$02 First character.
W $B0EB,$02 Character sprites.
W $B0ED,$02 Falling rubbish (not used).
W $B0EF,$02 Falling rubbish sprites (not used).
W $B0F1,$02 First position where falling rubbish can land (not used).
  $B0F3,$01 Mask for the random delay between falling rubbish.
  $B0F4,$01 Attribute for Trashman.
  $B0F5,$01 Number of frames between moves for Trashman.

t $B0F6 Messaging: Jerusalem Greeting
@ $B0F6 label=Messaging_Jerusalem_Greeting
D $B0F6 Displayed for a short while in the Jerusalem sub-game, by #R$9634.
  $B0F6,$1C,$1B:$01
. #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(greeting-jerusalem)

c $B112 Initialise: Jerusalem
@ $B112 label=Initialise_Jerusalem
D $B112 There is nothing to set up for the Jerusalem sub-game.
  $B112,$01 Return.

c $B113 Handler: Jerusalem
@ $B113 label=Handler_Jerusalem
D $B113 Moves the characters, who walk to the wall, stay there for a while and
. then leave again.
  $B113,$05 Set the attribute to #INK($00), using *#R$99AA.
  $B118,$06 Return if *#R$7207 is zero.
N $B11E Choose whether to bring in a new character, or to let one leave the
. wall. The more characters there are at the wall, the more likely it is that
. one will leave.
  $B11E,$03 Call #R$9619.
  $B121,$03 Fetch the random number from *#R$99A5.
  $B124,$03 Point #REGhl at the number of characters at the wall: #R$77FE.
  $B127,$02,b$01 Keep only bits 0-3.
  $B129,$01 Compare this with the number of characters at the wall.
  $B12A,$02 Start with bringing in a new character.
  $B12C,$02 Jump to #R$B130 if the random number is equal or higher.
  $B12E,$02 Let one leave the wall instead.
N $B130 Move to the next character, going back to the start after the last one.
@ $B130 label=Jerusalem_Character_Next
  $B130,$07 Point #REGhl at the character #N($0038,$04,$04) bytes after
. *#R$99E3.
  $B137,$05 Jump to #R$B13F if this isn't past the last character.
  $B13C,$03 Go back to the first character: #R$7240.
N $B13F Make this the active character, then see what it's doing.
@ $B13F label=Jerusalem_Character_Select
  $B13F,$03 Write #REGhl to *#R$99E3.
  $B142,$05 Jump to #R$B1D3 if this character is walking about.
  $B147,$07 Jump to #R$B130 if *#R$77FF has reached the maximum of #N$07.
  $B14E,$04 Jump to #R$B172 if it's time for a new character.
  $B152,$04 Jump to #R$B130 if this character isn't at the wall.
N $B156 This character has finished at the wall, so start walking back down.
  $B156,$02 Set the character's state to walking (bit 7) and leaving (bit 0).
  $B158,$03 Call #R$994D.
  $B15B,$03 Point #REGhl at the active character, using *#R$99E3.
  $B15E,$03 Call #R$9439.
  $B161,$04 Increase *#R$77FF by one.
  $B165,$04 Decrease *#R$77FE by one.
  $B169,$04 Point #REGix at the active character, using *#R$99E3.
  $B16D,$02 Set the direction to down.
  $B16F,$03 Jump to #R$B27F.
N $B172 Bring in a new character, from a random edge of the playarea.
@ $B172 label=Jerusalem_Character_New
  $B172,$04 Jump to #R$B130 if this character is at the wall.
  $B176,$02 Set the character's state to walking (bit 7) and new (bit 2).
  $B178,$03 Call #R$9439.
  $B17B,$04 Increase *#R$77FF by one.
N $B17F Choose between the bottom edge and the two sides.
@ $B17F label=Jerusalem_Character_ChooseEdge
  $B17F,$03 Call #R$9619.
  $B182,$03 Fetch the random number from *#R$99A5.
  $B185,$02 Test bit 0 of the random number.
  $B187,$04 Point #REGix at the active character, using *#R$99E3.
  $B18B,$02 Jump to #R$B1A2 if the bit was not set.
  $B18D,$02 Set the direction to up.
  $B18F,$03 Point #REGhl at the bottom row: #R$7DC0.
  $B192,$02,b$01 Keep only bits 1-5 (a random column).
  $B194,$02 Jump to #R$B19A if this isn't the leftmost column.
  $B196,$02 Move away from the corner.
  $B198,$02 Jump to #R$B1B1.
N $B19A Avoid the other corner too.
@ $B19A label=Jerusalem_Character_CheckCorner
  $B19A,$04 Jump to #R$B1B1 if this isn't the rightmost column.
  $B19E,$02 Move away from the corner.
  $B1A0,$02 Jump to #R$B1B1.
N $B1A2 Use the left or the right edge instead.
@ $B1A2 label=Jerusalem_Character_SideEdge
  $B1A2,$02 Test bit 5 of the random number.
  $B1A4,$03 Point #REGhl at the right edge: #R$7C3E.
  $B1A7,$02 Set the direction to left.
  $B1A9,$02 Jump to #R$B1AF if the bit was set.
  $B1AB,$02 Use the left edge instead.
  $B1AD,$02 Set the direction to right.
N $B1AF The edge has been chosen, so now choose how far down to start.
@ $B1AF label=Jerusalem_Character_SideRow
  $B1AF,$02,b$01 Keep only bits 6-7 (a random row).
N $B1B1 Try somewhere else if the position is already taken.
@ $B1B1 label=Jerusalem_Character_Place
  $B1B1,$04 Add the row or the column to the position.
  $B1B5,$06 Write the position to the character.
  $B1BB,$04 Fetch the flags of the topmost item in this cell.
  $B1BF,$02,b$01 Keep only bits 1 and 5-6.
  $B1C1,$02 Jump to #R$B17F if something is in the way.
  $B1C3,$03 Write the direction to the character's frame.
  $B1C6,$03 Fetch the random number from *#R$99A5.
  $B1C9,$02,b$01 Keep only bits 0-3.
  $B1CB,$05 Write this plus #N$08 to the character's delay.
  $B1D0,$03 Jump to #R$9929.
N $B1D3 This character is already in use.
@ $B1D3 label=Jerusalem_Character_Active
  $B1D3,$03 Call #R$9439.
  $B1D6,$04 Point #REGix at the active character, using *#R$99E3.
  $B1DA,$06 Jump to #R$B1E7 if the character isn't in the middle of a step.
  $B1E0,$04 Finish the step.
  $B1E4,$03 Jump to #R$B28C.
N $B1E7 Has the character walked off the edge of the playarea? New characters
. start there, so they aren't checked until their second turn.
@ $B1E7 label=Jerusalem_Character_CheckEdge
  $B1E7,$06 Fetch the position of the character.
  $B1ED,$04 Test if the character is new.
  $B1F1,$04 The character won't be new next time.
  $B1F5,$02 Jump to #R$B206 if the character was new.
  $B1F7,$03 Call #R$9604.
  $B1FA,$02 Jump to #R$B206 if the character is still inside the playarea.
  $B1FC,$04 Mark the character as no longer being in use.
  $B200,$03 Call #R$9942.
  $B203,$03 Jump to #R$B25B.
N $B206 Take a step forward, unless it is time to turn.
@ $B206 label=Jerusalem_Character_Step
  $B206,$06 Decrease the delay by one and jump to #R$B262 if it is now zero.
  $B20C,$03 Call #R$9375.
  $B20F,$01 Store the flags in #REGe.
  $B210,$02,b$01 Keep only bits 1 and 5-6.
  $B212,$02 Jump to #R$B23D if something is in the way.
  $B214,$06 Write the new position to the character.
  $B21A,$04 Set the "taking a step" bit in the character's frame.
N $B21E If the character had no room to drop some rubbish earlier (see #R$97A2),
. there is a one in eight chance of trying again.
  $B21E,$06 Jump to #R$B28C if there is nothing to drop.
  $B224,$03 Fetch the random number from *#R$99A5.
  $B227,$02,b$01 Keep only bits 0-2.
  $B229,$04 Jump to #R$B28C if this is not equal to #N$06.
  $B22D,$07 Jump to #R$B28C if this cell is solid to Trashman but not to the
. characters, as the rubbish couldn't be collected.
  $B234,$04 There is nothing left to drop after this.
  $B238,$03 Call #R$994D.
  $B23B,$02 Jump to #R$B28C.
N $B23D Something is in the way. Was it Trashman?
@ $B23D label=Jerusalem_Character_Blocked
  $B23D,$02,b$01 Keep only bit 6.
  $B23F,$02 Jump to #R$B246 if it wasn't Trashman.
  $B241,$05 Set bit 4 ("Bumped into a character") of *#R$7200.
N $B246 Has the character arrived at the wall?
@ $B246 label=Jerusalem_Character_CheckWall
  $B246,$06 Jump to #R$B262 if the character is leaving.
  $B24C,$07 Jump to #R$B262 if the high byte of the character's position is not
. equal to #N$7A.
  $B253,$04 Set the character's state to "at the wall".
  $B257,$04 Increase *#R$77FE by one.
N $B25B There is one less character walking about.
@ $B25B label=Jerusalem_Character_StopWalking
  $B25B,$04 Decrease *#R$77FF by one.
  $B25F,$03 Jump to #R$B113.
N $B262 Turn to face another direction.
@ $B262 label=Jerusalem_Character_Turn
  $B262,$06 Jump to #R$B274 if the character is walking up or down.
  $B268,$02 Set the direction to down.
  $B26A,$06 Jump to #R$B27F if the character is leaving.
  $B270,$02 Set the direction to up, towards the wall.
  $B272,$02 Jump to #R$B27F.
N $B274 Choose between left and right.
@ $B274 label=Jerusalem_Character_TurnSideways
  $B274,$03 Fetch the random number from *#R$99A5.
  $B277,$02 Test bit 4 of the random number.
  $B279,$02 Set the direction to right.
  $B27B,$02 Jump to #R$B27F if the bit was set.
  $B27D,$02 Set the direction to left.
N $B27F Write the new direction, and how long to walk in it for.
@ $B27F label=Jerusalem_Character_SetDirection
  $B27F,$03 Write the direction to the character's frame.
  $B282,$03 Fetch the random number from *#R$99A5.
  $B285,$02,b$01 Keep only bits 0-3.
  $B287,$05 Write this plus #N$08 to the character's delay.
N $B28C Show the character's new frame and position.
@ $B28C label=Jerusalem_Character_Redraw
  $B28C,$03 Jump to #R$9926.

b $B28F Jerusalem Tile Map
@ $B28F label=Jerusalem_TileMap
D $B28F Unpacked by #R$90A2.
  $B28F,$0119,$08
  $B3A8,$01 Terminator.

b $B3A9 Jerusalem Attribute Map
@ $B3A9 label=Jerusalem_AttributeMap
D $B3A9 Unpacked by #R$90FC.
  $B3A9,$48,$08
  $B3F1,$01 Terminator.

b $B3F2 Jerusalem Collision Map
@ $B3F2 label=Jerusalem_CollisionMap
D $B3F2 Unpacked by #R$9194.
  $B3F2,$15,$08
  $B407,$01 Terminator.

b $B408 Jerusalem Palette
@ $B408 label=Jerusalem_Palette
D $B408 The attributes used by #R$B3A9.
  $B408,$01 #COLOUR(#PEEK(#PC)).
L $B408,$01,$0E

b $B416 Graphics: Jerusalem Tiles
@ $B416 label=Graphics_Jerusalem_Tiles
D $B416 The tiles which the map at #R$B28F is made from.
  $B416,$08 #UDG(#PC)
L $B416,$08,$10

b $B496 Sub-Game Data: Madrid
@ $B496 label=Madrid_Data
D $B496 The settings for the Madrid sub-game. Copied by #R$908B.
N $B496 #PUSHS #UDGTABLE { #LOCATION($8E9A)(madrid) } UDGTABLE# #POPS
W $B496,$02 Tile map: #R$B512.
W $B498,$02 Tile graphics: #R$B4C2.
W $B49A,$02 Attribute map: #R$B575.
W $B49C,$02 Palette: #R$B570.
  $B49E,$01 Header and footer attribute: #COLOUR(#PEEK(#PC)).
W $B49F,$02 Collision map: #R$B559.
W $B4A1,$02 Rubbish sprite.
@ $B4A3 label=Madrid_SubGame
W $B4A3,$02 Location subgame routine.
@ $B4A5 label=Madrid_SetUp
W $B4A5,$02 Initialisation routine.
W $B4A7,$02 Trashman's starting position.
W $B4A9,$02 Message for bumping into someone.
  $B4AB,$02 Running costs (in BCD).
  $B4AD,$02 Cash earned for each piece of rubbish (in BCD).
  $B4AF,$03 Points earned for each piece of rubbish (in BCD).
  $B4B2,$02 Fine for bumping into someone (in BCD).
  $B4B4,$01 Number of pieces of rubbish.
W $B4B5,$02 First character.
W $B4B7,$02 Character sprites.
W $B4B9,$02 Falling rubbish.
W $B4BB,$02 Falling rubbish sprites.
W $B4BD,$02 First position where falling rubbish can land.
  $B4BF,$01 Mask for the random delay between falling rubbish.
  $B4C0,$01 Attribute for Trashman.
  $B4C1,$01 Number of frames between moves for Trashman.

b $B4C2 Graphics: Madrid Tiles
@ $B4C2 label=Graphics_Madrid_Tiles
D $B4C2 The tiles which the map at #R$B512 is made from. The crowd is animated
. by #R$B7A9.
  $B4C2,$08 #UDG(#PC)
L $B4C2,$08,$0A

b $B512 Madrid Tile Map
@ $B512 label=Madrid_TileMap
D $B512 Unpacked by #R$90A2.
  $B512,$46,$08
  $B558,$01 Terminator.

b $B559 Madrid Collision Map
@ $B559 label=Madrid_CollisionMap
D $B559 Unpacked by #R$9194.
  $B559,$16,$08
  $B56F,$01 Terminator.

b $B570 Madrid Palette
@ $B570 label=Madrid_Palette
D $B570 The attributes used by #R$B575.
  $B570,$01 #COLOUR(#PEEK(#PC)).
L $B570,$01,$05

b $B575 Madrid Attribute Map
@ $B575 label=Madrid_AttributeMap
D $B575 Unpacked by #R$90FC.
  $B575,$31,$08
  $B5A6,$01 Terminator.

c $B5A7 Initialise: Madrid
@ $B5A7 label=Initialise_Madrid
D $B5A7 Sets up the Madrid sub-game.
N $B5A7 The crowd fills the top three rows of the playarea. Give each of them
. random colours.
  $B5A7,$04 Point #REGix at the first playarea cell: #R$6240.
  $B5AB,$02 Set a counter in #REGb for #N$60 cells.
N $B5AD Check each cell in the top three rows.
@ $B5AD label=Initialise_Madrid_Loop
  $B5AD,$03 Point #REGde at the tile to look for: #R$B4FA.
  $B5B0,$06 Fetch the graphic address of this cell.
  $B5B6,$05 Jump to #R$B607 if the cell uses this tile.
N $B5BB Choose a random attribute, using only the bits which were set in the
. original one.
@ $B5BB label=Initialise_Madrid_RandomColours
  $B5BB,$02 Stash the cell pointer on the stack.
  $B5BD,$03 Call #R$9619.
  $B5C0,$03 Fetch the random number from *#R$99A5.
  $B5C3,$02 Restore the cell pointer from the stack.
  $B5C5,$03 Keep only the bits which are also set in the cell's attribute.
  $B5C8,$02 Jump back to #R$B5BB to try again if there are none left.
  $B5CA,$04 Jump back to #R$B5BB to try again if this is #COLOUR$40.
N $B5CE This colour will show up, so use it.
@ $B5CE label=Initialise_Madrid_WriteAttribute
  $B5CE,$03 Write the new attribute to the cell.
  $B5D1,$05 Move to the next cell.
  $B5D6,$02 Decrease the cell counter by one and loop back to #R$B5AD until it
. is zero.
N $B5D8 Set up the bull, and draw it.
  $B5D8,$06 Write the bull's starting position (#R$7BA4) to *#R$7258(#N$725C).
  $B5DE,$06 Point *#R$99B8 at the bull's sprite cells (#R$7258(#N$7260)).
  $B5E4,$05 Write #N$01 to *#R$7258, so that the bull isn't standing still.
  $B5E9,$04 Set the attribute to #INK($00), using *#R$99AA.
  $B5ED,$03 Call #R$9929.
N $B5F0 Draw the scenery.
  $B5F0,$04 Point #REGix at the list of scenery: #R$B623.
  $B5F4,$07 Write the length of each sprite (#N($0020,$04,$04) bytes) to
. *#R$926E.
  $B5FB,$07 Write #R$7400(#N$7400) to *#R$99B8.
  $B602,$02 Set a counter in #REGb for #N$09 sprites.
  $B604,$03 Jump to #R$9226.
N $B607 This cell uses the same tile as #R$B4FA, so take the attribute from the
. cell above it and swap the INK with the PAPER.
@ $B607 label=Initialise_Madrid_SwapColours
  $B607,$02 Stash the cell pointer on the stack.
  $B609,$03 Set #REGde to minus #N($00BC,$04,$04), the distance to the attribute
. of the cell above.
  $B60C,$02 Point #REGhl at the attribute of the cell above (using the stack).
  $B60E,$01 Fetch the attribute.
  $B60F,$02,b$01 Keep only bits 0-2.
  $B611,$03 Rotate the INK left into the PAPER bits.
  $B614,$01 Store the new PAPER in #REGc.
  $B615,$01 Fetch the attribute again.
  $B616,$02,b$01 Keep only bits 3-5.
  $B618,$03 Rotate the PAPER right into the INK bits.
  $B61B,$01 Store the new INK in #REGe.
  $B61C,$01 Fetch the attribute again.
  $B61D,$02,b$01 Keep only bit 6 (BRIGHT).
  $B61F,$02 Merge in the new PAPER and the new INK.
  $B621,$02 Jump to #R$B5CE.

b $B623 Madrid Scenery
@ $B623 label=Madrid_Scenery
D $B623 The scenery sprites, drawn by #R$9226.
W $B623,$04,$02 Sprite definition and position.
  $B627,$01 #COLOUR(#PEEK(#PC)).
L $B623,$05,$09

b $B650 Madrid Scenery Sprites
@ $B650 label=Madrid_ScenerySprites
D $B650 The sprite definitions for the scenery at #R$B623. The tiles are at
. #R$B668.
W $B650,$02 Graphics address.
  $B652,$02 Width and height.
W $B654,$04,$02 Flags and priority address, and the offset.
L $B650,$08,$03

b $B668 Graphics: Madrid Scenery Tiles
@ $B668 label=Graphics_Madrid_SceneryTiles
D $B668 The tiles for the scenery in Madrid.
N $B668 #UDGTABLE(default,centre,centre,centre)
. { #UDGARRAY$02,$38($B668;$B678;$B670;$B680)(madrid-scenery-01)
. | #UDGARRAY$01,$38($B688)(madrid-scenery-02)
. | #UDGARRAY$01,$38($B690)(madrid-scenery-03) }
. UDGTABLE#
  $B668,$08 #UDG(#PC)
L $B668,$08,$06,$02

b $B698 Madrid Scenery Flags And Priorities
@ $B698 label=Madrid_SceneryFlagsAndPriorities
D $B698 Used by the sprite definitions at #R$B650.
  $B698,$05

c $B69D Handler: Madrid
@ $B69D label=Handler_Madrid
D $B69D Runs the crowd, the falling rubbish and the bull.
  $B69D,$03 Call #R$B7A9.
  $B6A0,$03 Call #R$B6A7.
  $B6A3,$03 Call #R$B6BC.
  $B6A6,$01 Return.

c $B6A7 Handler: Madrid Falling Rubbish
@ $B6A7 label=Handler_Madrid_FallingRubbish
D $B6A7 The crowd throws the rubbish into the bullring.
  $B6A7,$05 Set the attribute to #INK($02), using *#R$99AA.
  $B6AC,$03 Call #R$980E.
  $B6AF,$03 Call #R$98AB.
  $B6B2,$02 Set the high byte of the starting position.
  $B6B4,$01 Fetch the column.
  $B6B5,$02,b$01 Set bits 6-7, to start from the top row of the playarea.
  $B6B7,$01 Store the low byte of the starting position in #REGc.
  $B6B8,$03 Call #R$98F2.
  $B6BB,$01 Return.

c $B6BC Handler: Bull
@ $B6BC label=Handler_Bull
D $B6BC Moves the bull towards Trashman. The game is over for the player if it
. hits them.
  $B6BC,$07 Jump to #R$B6C8 if the player has not been hit by the bull.
  $B6C3,$04 Restore the stack pointer from *#R$99AE, to leave the sub-game.
  $B6C7,$01 Return.
N $B6C8 The player is still alive!
@ $B6C8 label=Handler_Bull_Play
  $B6C8,$05 Set the attribute to #INK($00), using *#R$99AA.
  $B6CD,$04 Point #REGix at the bull's state: #R$7258.
  $B6D1,$07 Jump to #R$B6DB if *#R$7207 is equal to #N$01.
  $B6D8,$03 Return if *#R$7207 is not equal to #N$05.
N $B6DB It's the bull's turn to move.
@ $B6DB label=Handler_Bull_Active
  $B6DB,$06 Decrease the bull's standing timer by one and jump to #R$B77E if it
. is not zero.
  $B6E1,$04 Reset the timer to #N($01), as the bull isn't standing still.
  $B6E5,$03 Point #REGhl at the bull's state: #R$7258.
  $B6E8,$03 Call #R$9439.
  $B6EB,$06 Jump to #R$B721 if the bull is in the middle of a step.
  $B6F1,$05 Decrease the delay by one and jump to #R$B727 if it is now zero.
  $B6F6,$06 Fetch the position of the bull.
  $B6FC,$03 Call #R$9375.
  $B6FF,$02,b$01 Keep only bits 0 and 6.
  $B701,$02 Jump to #R$B70F if there is nothing in the way.
  $B703,$04 Jump to #R$B727 if it's only the scenery.
N $B707 See #POKE(the_bull_doesnt_kill,The Bull Doesn't Kill).
  $B707,$05 Write #EVAL($08,$02,$08) ("Hit By The Bull") to *#R$EFFA.
  $B70C,$03 Jump to #R$9926.
N $B70F Nothing is in the way, so take a step forward.
@ $B70F label=Handler_Bull_Step
  $B70F,$05 Jump to #R$B727 if the high byte of the new position is equal to
. #N($7A), as this is too close to the top.
  $B714,$06 Write the new position to the bull.
  $B71A,$04 Set the "taking a step" bit in the bull's frame.
N $B71E Whether or not the bull has moved, it needs to be drawn again.
@ $B71E label=Handler_Bull_Redraw
  $B71E,$03 Jump to #R$9926.
N $B721 Finish the step which the bull was taking.
@ $B721 label=Handler_Bull_FinishStep
  $B721,$04 Clear the "taking a step" bit in the bull's frame.
  $B725,$02 Jump to #R$B71E.
N $B727 Turn the bull towards Trashman.
@ $B727 label=Handler_Bull_Turn
  $B727,$03 Call #R$97D7.
  $B72A,$04 Jump to #R$B731 if the vertical distance is equal to or higher than
. the horizontal distance.
  $B72E,$03 Swap the two directions, so that #REGb has the longer distance.
N $B731 The bull can't turn right around, so use the other direction if this one
. is behind it.
@ $B731 label=Handler_Bull_CheckBehind
  $B731,$03 Fetch the frame of the bull.
  $B734,$02,b$01 Keep only bits 3-4 (the direction).
  $B736,$02,b$01 Flip bit 4, to give the opposite direction.
  $B738,$03 Jump to #R$B73C if this isn't where the bull wants to go.
  $B73B,$01 Use the other direction.
N $B73C Choose how long to walk in this direction for.
@ $B73C label=Handler_Bull_SetDirection
  $B73C,$03 Write the direction to the bull's frame.
  $B73F,$03 Call #R$9619.
  $B742,$03 Fetch the random number from *#R$99A5.
  $B745,$02,b$01 Keep only bits 0-1.
  $B747,$02 Jump to #R$B755 for one move in every four.
  $B749,$09 Write this plus #N$05 to the bull's delay.
  $B752,$03 Jump to #R$B71E.
N $B755 Make the bull stand still for a while, stamping its feet.
@ $B755 label=Handler_Bull_Stamp
  $B755,$03 Call #R$9619.
  $B758,$03 Fetch the random number from *#R$99A5.
  $B75B,$02,b$01 Keep only bits 1-4.
  $B75D,$05 Write this plus #N$0A to *#R$7258.
  $B762,$07 Fetch the frame of the bull.
  $B769,$02,b$01 Keep only bits 3-4 (the direction).
  $B76B,$01 Divide the direction by two, to create an offset.
  $B76C,$07 Point #REGhl at the entry for this direction in #R$BA4E.
  $B773,$08 Copy the sprite cell and graphic addresses to #R$72B0.
  $B77B,$03 Jump to #R$B71E.
N $B77E The bull is standing still. Swap the graphics for its feet once every
. four times.
@ $B77E label=Handler_Bull_SwapFeet
  $B77E,$03 Fetch the time left for standing still.
  $B781,$02,b$01 Keep only bits 0-1.
  $B783,$01 Return for three out of every four times.
  $B784,$04 Point #REGix at the bull's feet, using *#R$72B0.
  $B788,$06 Fetch the graphic address which is being used.
  $B78E,$07 Swap this with the graphic address at *#R$72B2.
  $B795,$06 Write the other graphic address to the sprite cell.
  $B79B,$0A Fetch the position of the bull.
  $B7A5,$03 Call #R$9914.
  $B7A8,$01 Return.

c $B7A9 Handler: Madrid Crowd
@ $B7A9 label=Handler_Madrid_Crowd
D $B7A9 Animates one random member of the crowd each time. They only cheer when
. the bull is close to Trashman.
  $B7A9,$04 Point #REGix at the bull's state: #R$7258.
  $B7AD,$03 Call #R$97D7.
  $B7B0,$02 Merge the two distances together.
  $B7B2,$05 Reset bit 7 ("The bull is close by") of *#R$7200.
  $B7B7,$04 Jump to #R$B7C2 if either distance is #N$08 cells or more.
  $B7BB,$02 Set bit 7 ("The bull is close by") of *#R$7200.
N $B7BD #HTML(#AUDIO0(crowd-cheering.wav)(#INCLUDE(CrowdCheering)))
  $B7BD,$05 Set bit 2 of *#R$EFFF, to use the "rubbish dropped" noise for the
. cheering.
N $B7C2 Choose a random cell in the top three rows of the playarea.
@ $B7C2 label=Madrid_Crowd_ChooseCell
  $B7C2,$03 Call #R$9619.
  $B7C5,$03 Fetch the random number from *#R$99A5.
  $B7C8,$02,b$01 Keep only bits 1-7.
  $B7CA,$04 Jump back to #R$B7C2 to try again if this is past the third row.
  $B7CE,$08 Multiply the offset by three, as it's for a table with two bytes for
. each cell, but there are #N$06 bytes in a background cell.
  $B7D6,$01 Stash the original offset on the stack.
  $B7D7,$04 Add #R$6240(#N$6242), to point at the graphic address of the cell.
  $B7DB,$01 Stash the graphic address pointer on the stack.
  $B7DC,$03 Fetch the graphic address, with the low byte in #REGa and the high
. byte in #REGh.
  $B7DF,$03 Point #REGde at the first tile: #R$B4C2.
  $B7E2,$03 Subtract this from the graphic address, to give the tile offset.
  $B7E5,$01 Store the tile offset in #REGa.
  $B7E6,$04 Jump to #R$B7ED if this is one of the first four tiles.
  $B7EA,$02 This cell isn't one of the crowd, so tidy up the stack.
  $B7EC,$01 Return.
N $B7ED This is one of the crowd, so choose which of the two versions to use.
@ $B7ED label=Madrid_Crowd_SetTile
  $B7ED,$03 Point #REGhl at Trashman's state: #R$7200.
  $B7F0,$02,b$01 Set bit 4, for the cheering version.
  $B7F2,$04 Jump to #R$B7F8 if the bull is close by.
  $B7F6,$02,b$01 Flip bit 4, for the quiet version.
N $B7F8 #REGa is now the offset of the tile for this member of the crowd.
@ $B7F8 label=Madrid_Crowd_WriteTile
  $B7F8,$07 Add the tile offset to #R$B4C2.
  $B7FF,$02 Restore the graphic address pointer from the stack.
  $B801,$06 Write the new graphic address to the cell.
  $B807,$01 Restore the original offset from the stack.
  $B808,$04 Add it to #R$78C0 to give the position of the cell.
  $B80C,$03 Jump to #R$9914.

b $B80F Graphics: Madrid Rubbish
@ $B80F label=Graphics_Madrid_Rubbish
D $B80F The rubbish for the Madrid sub-game, which the crowd throws into the
. bullring.
W $B80F,$02 Graphics address.
  $B811,$02 Width and height.
W $B813,$04,$02 Flags and priority address, and the offset.
  $B817,$01 Flags and priority.
N $B818 The version for falling rubbish is two cells tall, so that it can be
. scrolled down.
W $B818,$02 Graphics address.
  $B81A,$02 Width and height.
W $B81C,$04,$02 Flags and priority address, and the offset.
  $B820,$08 #UDG(#PC)
  $B828,$08 #UDGARRAY$01,$38($B828)(rubbish-madrid)
  $B830,$08 #UDG(#PC)
  $B838,$02 Flags and priorities.

b $B83A Graphics: Bull
@ $B83A label=Graphics_Bull
D $B83A The sprite definitions for the bull, followed by the tiles which they
. use. It is moved by #R$B6BC.
N $B83A The bull standing, and taking a step.
. #UDGTABLE(default,centre,centre,centre,centre)
. { =h Right | =h Down | =h Left | =h Up }
. { #UDGARRAY$04,$38($B87A-$B8AA-$10;$B882-$B8B2-$10)(bull-1)
. | #UDGARRAY$01,$38($B90A-$B922-$08)(bull-2)
. | #UDGARRAY$04,$38($B94A-$B97A-$10;$B952-$B982-$10)(bull-3)
. | #UDGARRAY$01,$38($B9DA-$B9F2-$08)(bull-4) }
. { #UDGARRAY$05,$38($B8BA-$B8FA-$10;$B8C2-$B902-$10)(bull-5)
. | #UDGARRAY$01,$38($B92A-$B942-$08)(bull-6)
. | #UDGARRAY$05,$38($B98A-$B9CA-$10;$B992-$B9D2-$10)(bull-7)
. | #UDGARRAY$01,$38($B9FA-$BA12-$08)(bull-8) }
. UDGTABLE#
W $B83A,$02 Graphics address.
  $B83C,$02 Width and height.
W $B83E,$04,$02 Flags and priority address, and the offset.
L $B83A,$08,$08,$02
N $B87A Tiles.
  $B87A,$08 #UDG(#PC)
L $B87A,$08,$34,$02
N $BA1A Flags and priorities.
  $BA1A,$34

b $BA4E Graphics: Bull's Feet
@ $BA4E label=Graphics_Bull_Feet
D $BA4E The graphics which make the bull's feet move while it's standing still.
N $BA4E For each direction, the sprite cell to change and the other graphic to
. use. These are swapped while the bull is standing still.
W $BA4E,$10,$02
  $BA5E,$08 #UDG(#PC)
L $BA5E,$08,$03

b $BA76 Sub-Game Data: Munich
@ $BA76 label=Munich_Data
D $BA76 The settings for the Munich sub-game. Copied by #R$908B.
N $BA76 #PUSHS #UDGTABLE { #LOCATION($8EC9)(munich) } UDGTABLE# #POPS
W $BA76,$02 Tile map: #R$BFD9.
W $BA78,$02 Tile graphics: #R$BF09.
W $BA7A,$02 Attribute map: #R$BE97.
W $BA7C,$02 Palette: #R$BE90.
  $BA7E,$01 Header and footer attribute: #COLOUR(#PEEK(#PC)).
W $BA7F,$02 Collision map: #R$C09C.
W $BA81,$02 Rubbish sprite.
@ $BA83 label=Munich_SubGame
W $BA83,$02 Location subgame routine.
@ $BA85 label=Munich_SetUp
W $BA85,$02 Initialisation routine.
W $BA87,$02 Trashman's starting position.
W $BA89,$02 Message for bumping into someone.
  $BA8B,$02 Running costs (in BCD).
  $BA8D,$02 Cash earned for each piece of rubbish (in BCD).
  $BA8F,$03 Points earned for each piece of rubbish (in BCD).
  $BA92,$02 Fine for bumping into someone (in BCD).
  $BA94,$01 Number of pieces of rubbish.
W $BA95,$02 First character.
W $BA97,$02 Character sprites.
W $BA99,$02 Falling rubbish (not used).
W $BA9B,$02 Falling rubbish sprites (not used).
W $BA9D,$02 First position where falling rubbish can land (not used).
  $BA9F,$01 Mask for the random delay between falling rubbish.
  $BAA0,$01 Attribute for Trashman.
  $BAA1,$01 Number of frames between moves for Trashman.

t $BAA2 Messaging: Munich Greeting
@ $BAA2 label=Messaging_Munich_Greeting
D $BAA2 Displayed for a short while in the Munich sub-game, by #R$9634.
  $BAA2,$13,$12:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(greeting-munich)

c $BAB5 Initialise: Munich
@ $BAB5 label=Initialise_Munich
D $BAB5 Sets up the Munich sub-game.
N $BAB5 Set bit 7 of the flags for some of the cells, using a bitmap. This does
. the same as #R$B0AE.
  $BAB5,$02 Set a counter in #REGc for the #N$48 bytes in the bitmap.
  $BAB7,$04 Point #REGix at the first playarea cell: #R$6240.
  $BABB,$03 Each cell is #N($0006,$04,$04) bytes long.
  $BABE,$03 Point #REGhl at the bitmap: #R$BD4A.
N $BAC1 Each byte of the bitmap covers eight cells.
@ $BAC1 label=Initialise_Munich_Byte
  $BAC1,$02 Set a counter in #REGb for the #N$08 cells in each byte.
  $BAC3,$01 Fetch the next byte of the bitmap.
N $BAC4 Each bit is for one cell, going from left to right.
@ $BAC4 label=Initialise_Munich_Loop
  $BAC4,$01 Rotate the next bit into the carry flag.
  $BAC5,$02 Jump to #R$BACB if this cell shouldn't be marked.
  $BAC7,$04 Set bit 7 of the cell's flags.
N $BACB A cell which has a clear bit comes straight here, so its flags are left
. alone.
@ $BACB label=Initialise_Munich_Next
  $BACB,$02 Move to the next cell.
  $BACD,$02 Decrease the cell counter by one and loop back to #R$BAC4 until it
. is zero.
  $BACF,$01 Move to the next byte of the bitmap.
  $BAD0,$03 Decrease the byte counter by one and jump back to #R$BAC1 until it
. is zero.
  $BAD3,$06 Write #R$9A92 to *#R$99BA.
N $BAD9 Draw the scenery.
  $BAD9,$02 Set a counter in #REGb for #N$22 sprites.
  $BADB,$04 Point #REGix at the list of scenery: #R$BD92.
  $BADF,$07 Write the length of each sprite (#N($0018,$04,$04) bytes) to
. *#R$926E.
  $BAE6,$07 Write #R$7240 to *#R$99B8.
  $BAED,$03 Call #R$9226.
  $BAF0,$02 Set a counter in #REGb for #N$09 more sprites.
  $BAF2,$07 Write the length of each sprite (#N($0030,$04,$04) bytes) to
. *#R$926E.
  $BAF9,$03 Call #R$9226.
  $BAFC,$08 Write #N$07 to: #LIST
. { *#R$6000(#N$6192) }
. { *#R$6000(#N$6198) }
. LIST#
  $BB04,$01 Return.

c $BB05 Handler: Munich
@ $BB05 label=Handler_Munich
D $BB05 The waitresses put full mugs down on the tables, and the mugs are
. emptied at random. Collecting a full one makes Trashman unsteady; see #R$939D.
  $BB05,$07 Jump to #R$BB13 if *#R$7207 is not zero.
  $BB0C,$06 Write #R$76E8(#N$76E8) to *#R$99E3, which is the entry before the
. first waitress.
  $BB12,$01 Return.
N $BB13 One waitress is moved in each of the last four frames before Trashman
. moves, and the mugs and the drinkers are updated in the frame before those.
@ $BB13 label=Handler_Munich_NotZero
  $BB13,$05 Jump to #R$BBF1 if the counter is lower than #N$05.
  $BB18,$01 Return if it is not equal to #N$05.
N $BB19 Choose a random entry from the rubbish list.
  $BB19,$03 Call #R$9619.
  $BB1C,$04 Jump to #R$BB49 if the number is past the end of the list.
  $BB20,$0A Multiply it by #N($0A), which is the length of an entry.
  $BB2A,$04 Point #REGhl at the entry in #R$7E00.
  $BB2E,$04 Jump to #R$BB49 if the entry isn't in use.
  $BB32,$04 Jump to #R$BB49 if this mug is already empty.
  $BB36,$02 Mark the mug as empty.
  $BB38,$04 Fetch the position of the mug.
  $BB3C,$03 Move to the graphic address in the sprite cell.
  $BB3F,$06 Replace it with the empty mug, #R$BF11.
  $BB45,$01 Move the position to #REGhl.
  $BB46,$03 Jump to #R$9914.
N $BB49 Update the drinkers instead.
@ $BB49 label=Munich_Drinkers_Update
  $BB49,$05 Decrease *#R$7239 by one, and return if it is not zero.
  $BB4E,$07 Jump to #R$BB6D if nobody is drinking.
N $BB55 Put the mugs back down.
  $BB55,$04 Point #REGix at the group which is drinking.
  $BB59,$03 Use the graphics for not drinking: #R$BFA9.
  $BB5C,$03 Call #R$BB94.
  $BB5F,$05 Write #N$00 to *#R$723A.
  $BB64,$03 Call #R$9619.
  $BB67,$02,b$01 Keep only bits 0-6.
  $BB69,$03 Write the random delay to *#R$7239.
  $BB6C,$01 Return.
N $BB6D Choose one of the four groups at random, and make them drink.
@ $BB6D label=Munich_Drinkers_Start
  $BB6D,$03 Call #R$9619.
  $BB70,$02,b$01 Keep only bits 0-1.
  $BB72,$0D Point #REGix at this group in #R$BD36.
  $BB7F,$03 Use the graphics for drinking: #R$BFC1.
  $BB82,$04 Write the group pointer to *#R$723C.
  $BB86,$03 Call #R$BB94.
  $BB89,$05 Write #N$01 to *#R$723A.
  $BB8E,$05 Write #N$1E to *#R$7239.
  $BB93,$01 Return.
N $BB94 Change the graphics for a group of drinkers. #REGhl points to the
. graphics to use, and #REGix points to the group.
@ $BB94 label=Munich_Drinkers_Draw
  $BB94,$06 Fetch the address of the group's sprite cells.
  $BB9A,$03 Fetch the number of drinkers in the group.
  $BB9D,$03 Copy the sprite cell address to #REGix (using the stack).
  $BBA0,$03 Both the graphics and the sprite cells are #N$08 bytes long.
N $BBA3 Change the graphics of one drinker at a time.
@ $BBA3 label=Munich_Drinkers_Draw_Loop
  $BBA3,$01 Stash the graphics pointer on the stack.
  $BBA4,$02 Each drinker is three cells tall.
N $BBA6 Work down the drinker, one cell at a time.
@ $BBA6 label=Munich_Drinkers_Draw_Cell
  $BBA6,$04 Mark the cell as needing to be redrawn.
  $BBAA,$06 Write the new graphic address to the cell.
  $BBB0,$01 Move to the next graphic.
  $BBB1,$02 Move to the next sprite cell.
  $BBB3,$03 Decrease the cell counter by one and jump to #R$BBA6 until it is
. zero.
  $BBB6,$01 Restore the graphics pointer from the stack.
  $BBB7,$02 Decrease the drinker counter by one and loop back to #R$BBA3 until
. it is zero.
N $BBB9 Add the position of every cell to the redraw list.
  $BBB9,$04 Point #REGix at the group.
  $BBBD,$06 Fetch the address of the group's first entry in #R$BD92.
  $BBC3,$03 Fetch the number of drinkers in the group.
  $BBC6,$03 Copy the entry address to #REGix (using the stack).
  $BBC9,$03 Point #REGhl at the start of the redraw list: #R$99F0.
N $BBCC The new graphics won't be seen until the cells are in the redraw list.
@ $BBCC label=Munich_Drinkers_Redraw_Loop
  $BBCC,$06 Fetch the position of the drinker.
  $BBD2,$02 Each drinker is three cells tall.
N $BBD4 Add each of the three cells to the list.
@ $BBD4 label=Munich_Drinkers_Redraw_Cell
  $BBD4,$04 Write the position to the redraw list.
  $BBD8,$03 Decrease the cell counter by one and jump to #R$BBE4 if it is zero.
  $BBDB,$06 Move the position down one row, jumping to #R$BBD4 if the low byte
. didn't overflow.
  $BBE1,$01 Increase the high byte as well.
  $BBE2,$02 Jump to #R$BBD4.
N $BBE4 This drinker is done.
@ $BBE4 label=Munich_Drinkers_Redraw_Next
  $BBE4,$02 Decrease the drinker counter by one and jump to #R$BBEA if there are
. more.
  $BBE6,$03 Write the end of the list to *#R$99A7.
  $BBE9,$01 Return.
N $BBEA There is another drinker in this group.
@ $BBEA label=Munich_Drinkers_Redraw_ListEntry
  $BBEA,$05 Move to the next entry in #R$BD92.
  $BBEF,$02 Jump to #R$BBCC.
N $BBF1 Move the next waitress.
@ $BBF1 label=Munich_Waitress
  $BBF1,$05 Set the attribute to #INK($02), using *#R$99AA.
  $BBF6,$0A Add #N($0038,$04,$04) to *#R$99E3.
  $BC00,$05 Jump to #R$BCCE if this waitress isn't in use.
  $BC05,$03 Call #R$9439.
  $BC08,$04 Point #REGix at the active waitress, using *#R$99E3.
  $BC0C,$06 Jump to #R$BC2D if she isn't in the middle of a step.
N $BC12 Finish the step, and check if she has walked off the playarea.
  $BC12,$04 Clear the "taking a step" bit from the frame.
  $BC16,$0A Point #REGhl at the position one row below her.
  $BC20,$03 Call #R$9604.
  $BC23,$03 Jump to #R$9926 if she is still on the playarea.
  $BC26,$04 Mark this waitress as not in use.
  $BC2A,$03 Jump to #R$9942.
N $BC2D Has she just put a mug down?
@ $BC2D label=Munich_Waitress_CheckBending
  $BC2D,$06 Jump to #R$BC42 if she isn't bending down.
  $BC33,$03 Fetch her frame.
  $BC36,$02,b$01 Stand up, and turn around to face the other way.
  $BC38,$03 Write the new frame.
  $BC3B,$04 Walk for two steps before turning again.
  $BC3F,$03 Jump to #R$9926.
N $BC42 See what is in the next cell, unless it's time to turn.
@ $BC42 label=Munich_Waitress_Walk
  $BC42,$05 Decrease the delay by one and jump to #R$BCB0 if it is now zero.
  $BC47,$06 Fetch her position.
  $BC4D,$03 Call #R$9375.
  $BC50,$04 Jump to #R$BC8C if this isn't a table.
  $BC54,$04 Jump to #R$BC8C if there is already a mug on it.
N $BC58 Put a mug on the table. The table is solid, so the test for solid
. scenery in #R$9762 is turned off while this is done.
  $BC58,$05 Set the attribute to #INK($00), using *#R$99AA.
  $BC5D,$06 Use the position of the table for now.
  $BC63,$05 Write #N$10 to *#R$976D(#N$976E), to only test for rubbish.
  $BC68,$03 Call #R$994D.
  $BC6B,$04 Point #REGix at the active waitress, using *#R$99E3.
  $BC6F,$0C Restore her own position.
  $BC7B,$04 Set the "bending down" bit in the frame.
  $BC7F,$05 Set the attribute to #INK($02), using *#R$99AA.
  $BC84,$05 Restore *#R$976D(#N$976E) to #N$11.
  $BC89,$03 Jump to #R$9926.
N $BC8C It isn't an empty table, so can she walk there?
@ $BC8C label=Munich_Waitress_CheckCell
  $BC8C,$02,b$01 Keep only bits 1 and 4-6.
  $BC8E,$02 Jump to #R$BC9D if something is in the way.
  $BC90,$06 Write the new position.
  $BC96,$04 Set the "taking a step" bit in the frame.
  $BC9A,$03 Jump to #R$9926.
N $BC9D Is there a mug in the way?
@ $BC9D label=Munich_Waitress_CheckMug
  $BC9D,$04 Jump to #R$BCA7 if not.
  $BCA1,$04 Set the "bending down" bit in the frame.
  $BCA5,$02 Jump to #R$BC2D, which will turn her around.
N $BCA7 Is Trashman in the way?
@ $BCA7 label=Munich_Waitress_CheckTrashman
  $BCA7,$02,b$01 Keep only bit 6.
  $BCA9,$02 Jump to #R$BCB0 if not.
  $BCAB,$05 Set bit 4 ("bumped into a character") of *#R$7200.
N $BCB0 Turn to the left or to the right.
@ $BCB0 label=Munich_Waitress_Turn
  $BCB0,$03 Call #R$9619.
  $BCB3,$02,b$01 Keep only bit 4.
  $BCB5,$02,b$01 Set bit 3, so the direction always changes by a quarter turn.
  $BCB7,$04 Point #REGix at the active waitress, using *#R$99E3.
  $BCBB,$06 Flip these bits in the frame.
  $BCC1,$03 Fetch the random number from *#R$99A5.
  $BCC4,$02,b$01 Keep only bits 0-3.
  $BCC6,$05 Add #N$05 and write it as the delay before turning again.
  $BCCB,$03 Jump to #R$9926.
N $BCCE This waitress isn't in use, so bring her in from a random edge.
@ $BCCE label=Munich_Waitress_Enter
  $BCCE,$03 Call #R$9439.
N $BCD1 Keep trying until there is a free place to come in from.
@ $BCD1 label=Munich_Waitress_Enter_Loop
  $BCD1,$03 Call #R$9619.
  $BCD4,$04 Point #REGix at the active waitress, using *#R$99E3.
  $BCD8,$04 Jump to #R$BD1E to use one of the sides instead.
  $BCDC,$02 Use this bit to choose between the top and the bottom.
  $BCDE,$05 Start above the playarea, facing down.
  $BCE3,$02 Jump to #R$BCEA if the top was chosen.
  $BCE5,$05 Start below the playarea, facing up.
N $BCEA Use a random column on the chosen edge.
@ $BCEA label=Munich_Waitress_Enter_Column
  $BCEA,$02,b$01 Keep only bits 1-5 (the column).
  $BCEC,$02 Jump to #R$BCD1 if this is the leftmost column.
  $BCEE,$04 Jump to #R$BCD1 if this is the rightmost column.
  $BCF2,$02 Merge the column into the position.
N $BCF4 Try to bring the waitress in here.
@ $BCF4 label=Munich_Waitress_Enter_Try
  $BCF4,$03 Call #R$BD00, which only returns if something is in the way.
  $BCF7,$05 Try the doorway on the right-hand side instead, facing left.
  $BCFC,$03 Call #R$BD00.
  $BCFF,$01 Return.
N $BD00 Bring her in at this position, if it's empty. #REGhl holds the starting
. position, and #REGb holds the direction.
@ $BD00 label=Munich_Waitress_Place
  $BD00,$06 Write the direction to both of the frames.
  $BD06,$03 Call #R$9375.
  $BD09,$02,b$01 Keep only bits 1 and 5-6.
  $BD0B,$01 Return if something is in the way.
  $BD0C,$06 Write the position.
  $BD12,$04 Mark this waitress as in use.
  $BD16,$04 Set the "taking a step" bit in the frame.
  $BD1A,$01 Discard the return address.
  $BD1B,$03 Jump to #R$9929.
N $BD1E Start from the left or the right, on a random row.
@ $BD1E label=Munich_Waitress_Enter_Side
  $BD1E,$02,b$01 Keep only bits 4-7 (the row).
  $BD20,$05 Multiply it by four, to give the distance to the row.
  $BD25,$02 Use this bit to choose the side.
  $BD27,$05 Start from the left, facing right.
  $BD2C,$02 Jump to #R$BD33 if the left was chosen.
  $BD2E,$05 Start from the right, facing left.
N $BD33 Move down the chosen edge to a random row.
@ $BD33 label=Munich_Waitress_Enter_Row
  $BD33,$01 Add the distance to the row.
  $BD34,$02 Jump to #R$BCF4.

b $BD36 Munich Drinkers
@ $BD36 label=Munich_Drinkers
D $BD36 One entry for each of the four groups of drinkers which the routine at
. #R$BB05 can animate.
W $BD36,$04,$02
  $BD3A,$01
L $BD36,$05,$04

b $BD4A Munich Cell Flags
@ $BD4A label=Munich_CellFlags
D $BD4A One bit for each cell of the playarea, in #N$12 rows of #N$20. Unpacked
. by #R$BAB5.
  $BD4A,$48,b$04

b $BD92 Munich Scenery
@ $BD92 label=Munich_Scenery
D $BD92 The scenery sprites, drawn by #R$9226.
W $BD92,$04,$02 Sprite definition and position.
  $BD96,$01 #COLOUR(#PEEK(#PC)).
L $BD92,$05,$2B

b $BE69 Munich Scenery Sprites
@ $BE69 label=Munich_ScenerySprites
D $BE69 The sprite definitions for the scenery at #R$BD92. The tiles are at
. #R$BF49.
W $BE69,$02 Graphics address.
  $BE6B,$02 Width and height.
W $BE6D,$04,$02 Flags and priority address, and the offset.
  $BE71,$03 Flags and priorities.
W $BE74,$02 Graphics address.
  $BE76,$02 Width and height.
W $BE78,$04,$02 Flags and priority address, and the offset.
  $BE7C,$06 Flags and priorities.
W $BE82,$02 Graphics address.
  $BE84,$02 Width and height.
W $BE86,$04,$02 Flags and priority address, and the offset.
  $BE8A,$06 Flags and priorities.

b $BE90 Munich Palette
@ $BE90 label=Munich_Palette
D $BE90 The attributes used by #R$BE97.
  $BE90,$01 #COLOUR(#PEEK(#PC)).
L $BE90,$01,$07

b $BE97 Munich Attribute Map
@ $BE97 label=Munich_AttributeMap
D $BE97 Unpacked by #R$90FC.
  $BE97,$71,$08
  $BF08,$01 Terminator.

b $BF09 Graphics: Munich Tiles
@ $BF09 label=Graphics_Munich_Tiles
D $BF09 The tiles which the map at #R$BFD9 is made from.
  $BF09,$08 #UDG(#PC)
L $BF09,$08,$08

b $BF49 Graphics: Munich Scenery Tiles
@ $BF49 label=Graphics_Munich_SceneryTiles
D $BF49 The tiles for the scenery in Munich.
N $BF49 #UDGTABLE(default,centre,centre,centre)
. { #UDGARRAY$02,$38($BF49;$BF61;$BF51;$BF69;$BF59;$BF71)(munich-scenery-01)
. | #UDGARRAY$02,$38($BF79;$BF91;$BF81;$BF99;$BF89;$BFA1)(munich-scenery-02)
. | #UDGARRAY$01,$38($BFA9-$BFB9-$08)(munich-scenery-03) }
. UDGTABLE#
  $BF49,$08 #UDG(#PC)
L $BF49,$08,$12,$02

b $BFD9 Munich Tile Map
@ $BFD9 label=Munich_TileMap
D $BFD9 Unpacked by #R$90A2.
  $BFD9,$C2,$08
  $C09B,$01 Terminator.

b $C09C Munich Collision Map
@ $C09C label=Munich_CollisionMap
D $C09C Unpacked by #R$9194. This has no terminator, so the last two repeat
. counts come from #R$C13D. This does no harm, as they only change cells which
. are below the playarea.
  $C09C,$A1,$08

b $C13D Munich Rubbish Sprite
@ $C13D label=Munich_RubbishSprite
D $C13D The sprite definition for the rubbish in Munich. The tile is the first
. one at #R$BF09.
N $C13D #UDGARRAY$01,$38($BF09)(rubbish-munich)
W $C13D,$02 Graphics address.
  $C13F,$02 Width and height.
W $C141,$04,$02 Flags and priority address, and the offset.
  $C145,$01 Flags and priority.

b $C146 Sub-Game Data: Hong Kong
@ $C146 label=HongKong_Data
D $C146 The settings for the Hong Kong sub-game. Copied by #R$908B.
N $C146 #PUSHS #UDGTABLE { #LOCATION($8F2D)(hong-kong) } UDGTABLE# #POPS
W $C146,$02 Tile map: #R$C523.
W $C148,$02 Tile graphics: #R$C46F.
W $C14A,$02 Attribute map: #R$C612.
W $C14C,$02 Palette: #R$C608.
  $C14E,$01 Header and footer attribute: #COLOUR(#PEEK(#PC)).
W $C14F,$02 Collision map: #R$C66D.
W $C151,$02 Rubbish sprite.
@ $C153 label=HongKong_SubGame
W $C153,$02 Location subgame routine.
@ $C155 label=HongKong_SetUp
W $C155,$02 Initialisation routine.
W $C157,$02 Trashman's starting position.
W $C159,$02 Message for bumping into someone.
  $C15B,$02 Running costs (in BCD).
  $C15D,$02 Cash earned for each piece of rubbish (in BCD).
  $C15F,$03 Points earned for each piece of rubbish (in BCD).
  $C162,$02 Fine for bumping into someone (in BCD).
  $C164,$01 Number of pieces of rubbish.
W $C165,$02 First character.
W $C167,$02 Character sprites.
W $C169,$02 Falling rubbish (not used).
W $C16B,$02 Falling rubbish sprites (not used).
W $C16D,$02 First position where falling rubbish can land (not used).
  $C16F,$01 Mask for the random delay between falling rubbish.
  $C170,$01 Attribute for Trashman.
  $C171,$01 Number of frames between moves for Trashman.

c $C172 Initialise: Hong Kong
@ $C172 label=Initialise_HongKong
D $C172 Builds the dragon, which is three cells wide and ten cells tall with its
. head at the bottom. Each cell is a separate sprite, using #N$18 bytes; a
. sprite definition, then a character, then its sprite cell. The graphics are
. copied to #R$7530(#N$7530), #R$7588(#N$7588) and #R$75E0(#N$75E0) (one for
. each column), so that they can be changed while the dragon moves.
N $C172 Any scenery which can hide a sprite should always be in front.
  $C172,$03 Point #REGhl at the priority of the first playarea cell.
  $C175,$03 Each cell is #N($0006,$04,$04) bytes long.
N $C178 A priority of zero means there is no scenery here to hide behind.
@ $C178 label=Initialise_HongKong_Priority
  $C178,$05 Jump to #R$C17F if the priority is zero.
  $C17D,$02 Use the highest priority, #N$07.
N $C17F Move on, whether or not the priority was changed.
@ $C17F label=Initialise_HongKong_NextCell
  $C17F,$01 Move to the next cell.
  $C180,$05 Jump to #R$C178 until all of the cells are done.
N $C185 Build the left, the middle and the right column of the dragon.
  $C185,$04 Point #REGix at the sprites for the left column: #R$7240.
  $C189,$02 Set a counter in #REGb for the ten cells in each column.
  $C18B,$03 Point #REGhl at the graphics for the left column.
  $C18E,$02 Set the tail's counter, which goes down by two each time it moves.
  $C190,$03 Use the flags for no dragon: #R$C51F.
  $C193,$03 Call #R$C1EF.
  $C196,$04 Move to the sprites for the middle column.
  $C19A,$03 Point #REGhl at the graphics for the middle column.
  $C19D,$04 Use the same number of pixels and cells.
  $C1A1,$03 Use the flags for some of the dragon: #R$C521.
  $C1A4,$03 Call #R$C1EF.
  $C1A7,$04 Move to the sprites for the right column.
  $C1AB,$03 Point #REGhl at the graphics for the right column.
  $C1AE,$04 Use the same number of pixels and cells.
  $C1B2,$03 Use the flags for no dragon: #R$C51F.
  $C1B5,$03 Call #R$C1EF.
N $C1B8 Draw the scales on the body, which starts off straight.
  $C1B8,$03 Point #REGhl at the graphics for the middle column.
  $C1BB,$02 Set a counter in #REGb for #N$20 pairs of pixel lines.
  $C1BD,$02 Write the tip of the tail.
N $C1BF The same pattern is repeated down the whole of the body.
@ $C1BF label=Initialise_HongKong_Scales
  $C1BF,$06 Write the next pair of pixel lines.
  $C1C5,$02 Decrease the counter by one and loop back to #R$C1BF until it is
. zero.
  $C1C7,$06 Write #R$7230(#N$7230) to *#R$7239, which is the entry before the
. first cell.
  $C1CD,$05 Write the marker at the start of the table of offsets.
  $C1D2,$05 Set the starting column of the dragon, using *#R$723B.
N $C1D7 Copy the head to the end of each column.
  $C1D7,$03 Point #REGde at the head in the left column.
  $C1DA,$03 Point #REGhl at the graphics for the head: #R$C4EF.
  $C1DD,$03 Call #R$C1E9.
  $C1E0,$03 Point #REGde at the head in the middle column.
  $C1E3,$03 Call #R$C1E9.
  $C1E6,$03 Point #REGde at the head in the right column.
N $C1E9 Copy the graphics for one column of the head.
@ $C1E9 label=HongKong_CopyHead
  $C1E9,$05 Copy #N($0010,$04,$04) bytes (two tiles).
  $C1EE,$01 Return.
N $C1EF Build the sprites for one column of the dragon. #REGix points to the
. first cell, #REGb holds the number of cells and #REGa holds how many pixels
. the first one has left to move. #REGhl points to the graphics, and #REGde
. points to the flags and priority bytes.
@ $C1EF label=HongKong_BuildColumn
  $C1EF,$01 Stash the cell counter on the stack.
  $C1F0,$03 Write the number of pixels left to move.
  $C1F3,$06 Write the graphics address.
  $C1F9,$08 Set the width and the height to one cell.
  $C201,$06 Write the address of the flags and priority bytes.
  $C207,$05 Move to the next cell of the dragon.
  $C20C,$02 The next cell is #N$08 pixels further on.
  $C20E,$04 Move to the next graphic.
  $C212,$01 Restore the cell counter from the stack.
  $C213,$02 Decrease the cell counter by one and loop back to #R$C1EF until it
. is zero.
  $C215,$04 Make the last sprite two cells tall.
  $C219,$01 Return.

c $C21A Handler: Dragon
@ $C21A label=Handler_Dragon
D $C21A Moves one row of the dragon down by two pixels each frame. Once all of
. it has left the playarea, it starts again from the top in a new column.
  $C21A,$07 Point #REGhl at the row #N($0018,$04,$04) bytes after *#R$7239.
  $C221,$05 Jump to #R$C22C if this isn't past the last row.
  $C226,$03 Call #R$C69D.
  $C229,$03 Go back to the first row of the dragon: #R$6000(#N$7248).
N $C22C The head and the body are different colours.
@ $C22C label=Handler_Dragon_Row
  $C22C,$03 Write #REGhl to *#R$7239.
  $C22F,$03 Is this the last sprite, which holds most of the head?
  $C232,$02 Use #INK$02 for the body.
  $C234,$02 Jump to #R$C238 if this is the body.
  $C236,$02 Use #INK$06 for the head.
N $C238 The colour is now right for this part of the dragon.
@ $C238 label=Handler_Dragon_SetAttribute
  $C238,$03 Write the attribute to *#R$99AA.
  $C23B,$02 Set a counter in #REGb for the three columns.
  $C23D,$01 Fetch the number of pixels left to move.
  $C23E,$05 Jump to #R$C336 if this row hasn't entered the playarea yet.
  $C243,$05 Jump to #R$C2F1 if this row has reached the bottom.
  $C248,$03 Store the cell pointer at *#R$99E7.
  $C24B,$03 Call #R$C320.
  $C24E,$03 Call #R$C26F.
  $C251,$03 Point #REGhl at this row of the dragon, using *#R$99E7.
  $C254,$02 Set a counter in #REGb for the three columns.
N $C256 Handle the three cells of this row, one column at a time.
@ $C256 label=Handler_Dragon_Column
  $C256,$01 Stash the column counter on the stack.
  $C257,$03 Write the cell pointer to *#R$99E7.
  $C25A,$07 Write the address of its sprite definition to *#R$99E9.
  $C261,$03 Call #R$C2ED.
  $C264,$07 Move to the same row of the next column.
  $C26B,$01 Restore the column counter from the stack.
  $C26C,$02 Decrease the column counter by one and loop back to #R$C256 until it
. is zero.
  $C26E,$01 Return.
N $C26F Is there anything in front of this row? This is only checked when it's
. about to move into a new cell.
@ $C26F label=Dragon_CheckCollision
  $C26F,$04 Point #REGix at this row of the dragon, using *#R$7239.
  $C273,$02 Set a counter in #REGb for the three columns.
  $C275,$03 Fetch the number of pixels left to move.
  $C278,$02,b$01 Keep only bits 0-2.
  $C27A,$01 Return if it's still within the same cell.
N $C27B Only the parts of a cell which matter are tested; the inside halves of
. the left and right columns, and the edges of the middle column.
@ $C27B label=Dragon_CheckCollision_Loop
  $C27B,$01 Stash the column counter on the stack.
  $C27C,$02 Set the mask for the middle column.
  $C27E,$04 Jump to #R$C28A if this is the middle column.
  $C282,$02 Set the mask for the left column.
  $C284,$04 Jump to #R$C28A if this is the left column.
  $C288,$02 Set the mask for the right column.
N $C28A The mask holds the pixels to test in this column.
@ $C28A label=Dragon_CheckCollision_Graphic
  $C28A,$06 Fetch the graphic address.
  $C290,$03 Fetch the height of the sprite.
  $C293,$02 Load the distance to the row below into #REGe.
  $C295,$02 Set a counter in #REGb for #N$08 pixel lines.
  $C297,$04 Jump to #R$C29D if the sprite is one cell tall.
  $C29B,$02 Set a counter in #REGb for #N$10 pixel lines.
N $C29D Are there any pixels here at all?
@ $C29D label=Dragon_CheckCollision_Pixels
  $C29D,$02 Start with no pixels set.
N $C29F Combine the lines, as it only matters if there is a pixel somewhere.
@ $C29F label=Dragon_CheckCollision_Pixels_Loop
  $C29F,$01 Merge in the next pixel line.
  $C2A0,$01 Apply the mask.
  $C2A1,$02 Jump to #R$C2AB if any of the pixels are set.
  $C2A3,$01 Move to the next pixel line.
  $C2A4,$02 Decrease the pixel line counter by one and loop back to #R$C29F
. until it is zero.
  $C2A6,$03 The dragon isn't in this cell, so use #R$C51F (not solid).
  $C2A9,$02 Jump to #R$C2DE.
N $C2AB The dragon is in this cell, so check the cell below.
@ $C2AB label=Dragon_CheckCollision_Below
  $C2AB,$09 Point #REGhl at the position of the cell below.
  $C2B4,$04 Fetch the flags of the topmost item in the cell.
  $C2B8,$02,b$01 Keep only bits 5-7.
  $C2BA,$02 Jump to #R$C2D6 if there is nobody there.
  $C2BC,$04 Jump to #R$C2D6 if it's another part of the dragon.
  $C2C0,$04 Jump to #R$C2C9 if it isn't Trashman.
  $C2C4,$05 Set bit 4 ("bumped into a character") of *#R$7200.
N $C2C9 Something is in the way, so this row has to wait.
@ $C2C9 label=Dragon_CheckCollision_Wait
  $C2C9,$01 Tidy up the stack.
  $C2CA,$01 Discard the return address, to skip moving this row.
  $C2CB,$0A Move *#R$7239 back, so that the same row is tried again.
  $C2D5,$01 Return.
N $C2D6 Nothing is in the way.
@ $C2D6 label=Dragon_CheckCollision_Clear
  $C2D6,$03 Use the solid flags: #R$C521.
  $C2D9,$02 Load the distance to two rows below into #REGe.
  $C2DB,$03 Decrease the height by one and jump to #R$C2AB if there is another
. cell to check.
N $C2DE Use these flags for this column of the dragon.
@ $C2DE label=Dragon_CheckCollision_SetFlags
  $C2DE,$06 Write the address of the flags to the sprite definition.
  $C2E4,$05 Move to the next column.
  $C2E9,$01 Restore the column counter from the stack.
  $C2EA,$02 Decrease the column counter by one and loop back to #R$C27B until it
. is zero.
  $C2EC,$01 Return.
N $C2ED #R$980E discards its return address, so this gives it one to discard.
@ $C2ED label=Dragon_MoveCell
  $C2ED,$03 Call #R$980E.
  $C2F0,$01 Return.
N $C2F1 This row has reached the bottom, so remove it.
@ $C2F1 label=Dragon_RemoveRow
  $C2F1,$05 Jump to #R$C304 if this isn't the head.
N $C2F6 Choose a new column for the next time.
@ $C2F6 label=Dragon_ChooseColumn
  $C2F6,$03 Call #R$9619.
  $C2F9,$02,b$01 Keep only bits 1-3.
  $C2FB,$04 Jump to #R$C2F6 if the number is too high.
  $C2FF,$05 Add #N$9A and write it to *#R$723B.
N $C304 Erase the three cells of this row.
@ $C304 label=Dragon_RemoveRow_Loop
  $C304,$01 Stash the column counter on the stack.
  $C305,$02 Reset the number of pixels left to move.
  $C307,$02 Stash the cell pointer on the stack twice.
  $C309,$03 Call #R$9439.
  $C30C,$02 Restore the cell pointer from the stack.
  $C30E,$06 Point #REGbc at the sprite definition.
  $C314,$03 Call #R$9403.
  $C317,$01 Restore the cell pointer from the stack.
  $C318,$04 Move to the same row of the next column.
  $C31C,$01 Restore the column counter from the stack.
  $C31D,$02 Decrease the column counter by one and loop back to #R$C304 until it
. is zero.
  $C31F,$01 Return.
N $C320 Reset the flags of the cells which the dragon passes through below the
. playarea, so that it isn't drawn there.
@ $C320 label=Dragon_HideBelowPlayarea
  $C320,$02 Set a counter in #REGb for #N$09 cells.
  $C322,$03 Point #REGhl at the first row below the playarea.
  $C325,$03 Each cell is #N($0006,$04,$04) bytes long.
  $C328,$03 Call #R$C330.
  $C32B,$03 Point #REGhl at the second row below the playarea.
  $C32E,$02 Set a counter in #REGb for #N$09 cells.
N $C330 This also clears the flag which asks for the cell to be redrawn.
@ $C330 label=Dragon_HideBelowPlayarea_Loop
  $C330,$02 Set only the "solid to Trashman" flag.
  $C332,$01 Move to the next cell.
  $C333,$02 Decrease the cell counter by one and loop back to #R$C330 until it
. is zero.
  $C335,$01 Return.
N $C336 This row hasn't entered the playarea yet.
@ $C336 label=Dragon_EnterRow
  $C336,$02 Jump to #R$C362 if it isn't time to enter.
  $C338,$04 Fetch the column of the dragon from *#R$723B.
N $C33C Handle the three cells of this row, one column at a time.
@ $C33C label=Dragon_EnterRow_Loop
  $C33C,$01 Stash the counter and the column on the stack.
  $C33D,$02 Decrease the number of pixels left to move by two.
  $C33F,$02 Stash the cell pointer on the stack twice.
  $C341,$01 Fetch the column.
  $C342,$03 Call #R$9439.
  $C345,$02 Restore the cell pointer from the stack.
  $C347,$07 Set the position to just above the playarea.
  $C34E,$06 Point #REGbc at the sprite definition.
  $C354,$03 Call #R$941E.
  $C357,$01 Restore the cell pointer from the stack.
  $C358,$04 Move to the same row of the next column.
  $C35C,$01 Restore the counter and the column from the stack.
  $C35D,$02 Move one cell to the right.
  $C35F,$02 Decrease the column counter by one and loop back to #R$C33C until it
. is zero.
  $C361,$01 Return.
N $C362 Just count down.
@ $C362 label=Dragon_WaitRow
  $C362,$03 Load the distance to the next column into #REGde.
N $C365 Each of the three columns has its own counter.
@ $C365 label=Dragon_WaitRow_Loop
  $C365,$02 Decrease the number of pixels left to move by two.
  $C367,$01 Move to the same row of the next column.
  $C368,$02 Decrease the column counter by one and loop back to #R$C365 until it
. is zero.
  $C36A,$01 Return.

c $C36B Handler: Hong Kong
@ $C36B label=Handler_HongKong
D $C36B Moves the dragon, then one of the characters.
  $C36B,$03 Call #R$C21A.
  $C36E,$06 Return if *#R$7207 is equal to or higher than #N$05.
  $C374,$05 Set the attribute to #INK($06), using *#R$99AA.
N $C379 Move to the next character, going back to the start after the last one.
  $C379,$07 Point #REGhl at the character #N($0038,$04,$04) bytes after
. *#R$99E3.
  $C380,$05 Jump to #R$C388 if this isn't past the last character.
  $C385,$03 Go back to the first character: #R$7690(#N$7690).
N $C388 Make this the active character, then see what it's doing.
@ $C388 label=HongKong_Character
  $C388,$03 Write #REGhl to *#R$99E3.
  $C38B,$04 Jump to #R$C3FF if this character isn't in use.
  $C38F,$03 Call #R$9439.
  $C392,$04 Point #REGix at the active character, using *#R$99E3.
  $C396,$03 Fetch the frame of the character.
  $C399,$04 Jump to #R$C3B9 if they are in the middle of a step.
  $C39D,$06 Fetch the position of the character.
  $C3A3,$03 Call #R$9604.
  $C3A6,$03 Fetch the direction.
  $C3A9,$02 Jump to #R$C3B2 if they are still on the playarea.
  $C3AB,$04 Mark the character as not in use.
  $C3AF,$03 Jump to #R$9942.
N $C3B2 Keep going in the same direction if possible.
@ $C3B2 label=HongKong_Character_Continue
  $C3B2,$03 Call #R$C435.
  $C3B5,$02 Set the "taking a step" bit in the new frame.
  $C3B7,$02 Jump to #R$C3E4 if nothing is in the way.
N $C3B9 Take the next direction from the table.
@ $C3B9 label=HongKong_Character_Turn
  $C3B9,$04 Clear the "taking a step" bit from the frame.
  $C3BD,$02 Set a counter in #REGd for #N$08 attempts.
N $C3BF Try each direction in turn, until there is one which isn't blocked.
@ $C3BF label=HongKong_Character_Turn_Loop
  $C3BF,$03 Point #REGhl at the table of directions: #R$C450.
  $C3C2,$04 Move to the next entry in the table.
  $C3C6,$02,b$01 Keep only bits 0-3.
  $C3C8,$03 Write the new table index to the character.
  $C3CB,$05 Fetch the direction from the table.
  $C3D0,$06 Jump to #R$9926 if they are already facing this way.
  $C3D6,$01 Store the direction in #REGe.
  $C3D7,$03 Call #R$C435.
  $C3DA,$02 Jump to #R$C3E4 if nothing is in the way.
  $C3DC,$03 Decrease the attempts counter by one and jump to #R$C3BF until it is
. zero.
  $C3DF,$04 Every way is blocked, so stay here.
  $C3E3,$01 Return.
N $C3E4 Take the step.
@ $C3E4 label=HongKong_Character_Step
  $C3E4,$06 Write the new position.
  $C3EA,$02 Set the "taking a step" bit in the new frame.
  $C3EC,$03 Write the new frame.
  $C3EF,$03 Call #R$9926.
N $C3F2 Drop some rubbish for one step in every sixteen.
  $C3F2,$03 Call #R$9619.
  $C3F5,$03 Return if the number is lower than #N$F0.
  $C3F8,$04 Point #REGix at the active character, using *#R$99E3.
  $C3FC,$03 Jump to #R$994D.
N $C3FF This character isn't in use, so bring them in from the top.
@ $C3FF label=HongKong_Character_Enter
  $C3FF,$03 Call #R$9439.
  $C402,$03 Call #R$9619.
  $C405,$03 Return if the number is equal to or higher than #N$0F.
  $C408,$04 Point #REGix at the active character, using *#R$99E3.
  $C40C,$02 Set the high byte of the position.
  $C40E,$01 Double the random number.
  $C40F,$02,b$01 Keep only bits 1-4.
  $C411,$03 Add the first column, to give the low byte of the position.
  $C414,$02 They will be facing down.
  $C416,$03 Call #R$9378.
  $C419,$02,b$01 Keep only bits 5-6.
  $C41B,$01 Return if someone is in the way.
  $C41C,$04 Mark the character as in use.
  $C420,$06 Write the position.
  $C426,$04 Write the frame: facing down, and taking a step.
  $C42A,$03 Fetch the random number from *#R$99A5.
  $C42D,$02,b$01 Keep only bits 0 and 3.
  $C42F,$03 Write the starting index for the table of directions.
  $C432,$03 Jump to #R$9929.
N $C435 Test if someone is in the way. #REGa holds the direction to test. This
. returns the neighbouring position in #REGhl, with the zero flag set if nobody
. is there.
@ $C435 label=HongKong_CheckDirection
  $C435,$06 Fetch the previous position.
  $C43B,$03 Call #R$9378.
  $C43E,$02,b$01 Keep only bits 5-6.
  $C440,$01 Return if nobody is there.
  $C441,$01 Stash the result on the stack.
  $C442,$02,b$01 Keep only bit 6.
  $C444,$02 Jump to #R$C44E if it isn't Trashman.
  $C446,$03 Fetch Trashman's state from *#R$7200.
  $C449,$02,b$01 Set bit 4 ("bumped into a character").
  $C44B,$03 Write #REGa to *#R$7200.
N $C44E The caller tests the result, so it has to be put back first.
@ $C44E label=HongKong_CheckDirection_Return
  $C44E,$01 Restore the result from the stack.
  $C44F,$01 Return.

b $C450 Hong Kong Directions
@ $C450 label=HongKong_Directions
D $C450 The directions which the characters try, in order. See
. #R$C36B.
  $C450,$10,$08

t $C460 Messaging: Hong Kong Greeting
@ $C460 label=Messaging_HongKong_Greeting
D $C460 Displayed for a short while in the Hong Kong sub-game, by #R$9634.
  $C460,$0F,$0E:$01
. #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(greeting-hong-kong)

b $C46F Graphics: Hong Kong Tiles
@ $C46F label=Graphics_HongKong_Tiles
D $C46F The tiles which the map at #R$C523 is made from.
  $C46F,$08 #UDG(#PC)
L $C46F,$08,$10

b $C4EF Graphics: Dragon
@ $C4EF label=Graphics_Dragon
D $C4EF The tiles for the head of the dragon, and the flags and priorities for
. all of its cells.
N $C4EF The head of the dragon. The body is made by the routine at #R$C172.
. #UDGARRAY$03,$38($C4EF;$C4FF;$C50F;$C4F7;$C507;$C517)(dragon-head)
  $C4EF,$08 #UDG(#PC)
L $C4EF,$08,$06,$02
N $C51F The flags and priorities for a cell without any of the dragon in it.
  $C51F,$02
N $C521 The flags and priorities for a cell with some of the dragon in it.
  $C521,$02

b $C523 Hong Kong Tile Map
@ $C523 label=HongKong_TileMap
D $C523 Unpacked by #R$90A2.
  $C523,$E4,$08
  $C607,$01 Terminator.

b $C608 Hong Kong Palette
@ $C608 label=HongKong_Palette
D $C608 The attributes used by #R$C612.
  $C608,$01 #COLOUR(#PEEK(#PC)).
L $C608,$01,$0A

b $C612 Hong Kong Attribute Map
@ $C612 label=HongKong_AttributeMap
D $C612 Unpacked by #R$90FC.
  $C612,$5A,$08
  $C66C,$01 Terminator.

b $C66D Hong Kong Collision Map
@ $C66D label=HongKong_CollisionMap
D $C66D Unpacked by #R$9194.
  $C66D,$2F,$08
  $C69C,$01 Terminator.

c $C69D Wriggle Dragon
@ $C69D label=Wriggle_Dragon
D $C69D Moves a random part of the dragon's body left or right by one pixel. The
. table at #R$6000(#N$7639) holds how far each of the #N$40 pixel lines has been
. moved, so that the lines next to each other never get too far apart.
  $C69D,$03 Call #R$9619.
  $C6A0,$02,b$01 Keep only bits 2-5 (the first pixel line).
  $C6A2,$03 Store it in #REGde.
  $C6A5,$04 Point #REGhl at this line in the left column of graphics.
  $C6A9,$03 Call #R$9619.
  $C6AC,$02,b$01 Keep only bits 2-4 (the number of pixel lines).
  $C6AE,$01 Store the pixel line counter in #REGb.
  $C6AF,$06 Point #REGix at the offset for this line.
  $C6B5,$05 Jump to #R$C6BE if the last line is lower than #N$70.
  $C6BA,$04 Limit the counter.
N $C6BE Move the lines to either the left or the right at random.
@ $C6BE label=Wriggle_Dragon_ChooseSide
  $C6BE,$07 Jump to #R$C70E to move to the right, depending on another random
. bit.
N $C6C5 Move to the left, starting with the right column of graphics.
  $C6C5,$04 Move to the right column of graphics.
  $C6C9,$03 Set #REGde to minus #N($0058,$04,$04), the distance to the previous
. column.
  $C6CC,$09 Return if this line is already further left than the line above.
N $C6D5 Move this line to the left, unless it's already at the edge.
@ $C6D5 label=Wriggle_Dragon_Left
  $C6D5,$07 Jump to #R$C6ED if this line can't move any further to the left.
  $C6DC,$03 Decrease the offset by one.
  $C6DF,$01 Stash the graphics pointer on the stack.
  $C6E0,$0C Rotate all three bytes of the pixel line left.
  $C6EC,$01 Restore the graphics pointer from the stack.
N $C6ED Move on, whether or not this line was moved.
@ $C6ED label=Wriggle_Dragon_Left_Next
  $C6ED,$03 Move to the next pixel line.
  $C6F0,$05 Jump to #R$C704 if this is the start of the head.
  $C6F5,$02 Decrease the pixel line counter by one and loop back to #R$C6D5
. until it is zero.
  $C6F7,$09 Return unless the next line has been left two pixels behind.
  $C700,$02 Move one more line.
  $C702,$02 Jump to #R$C6D5.
N $C704 The next lines are the head, which has to move as one piece.
@ $C704 label=Wriggle_Dragon_Left_Head
  $C704,$06 Return if the head can't move any further to the left.
  $C70A,$02 The head has #N$10 pixel lines.
  $C70C,$02 Jump to #R$C6D5.
N $C70E Move to the right.
@ $C70E label=Wriggle_Dragon_ToRight
  $C70E,$09 Return if this line is already further right than the line above.
  $C717,$03 Set #REGde to #N($0058,$04,$04), the distance to the next column.
N $C71A Move this line to the right, unless it's already at the edge.
@ $C71A label=Wriggle_Dragon_Right
  $C71A,$07 Jump to #R$C732 if this line can't move any further to the right.
  $C721,$03 Increase the offset by one.
  $C724,$01 Stash the graphics pointer on the stack.
  $C725,$0C Rotate all three bytes of the pixel line right.
  $C731,$01 Restore the graphics pointer from the stack.
N $C732 Move on, whether or not this line was moved.
@ $C732 label=Wriggle_Dragon_Right_Next
  $C732,$03 Move to the next pixel line.
  $C735,$05 Jump to #R$C749 if this is the start of the head.
  $C73A,$02 Decrease the pixel line counter by one and loop back to #R$C71A
. until it is zero.
  $C73C,$09 Return unless the next line has been left two pixels behind.
  $C745,$02 Move one more line.
  $C747,$02 Jump to #R$C71A.
N $C749 The next lines are the head, which has to move as one piece.
@ $C749 label=Wriggle_Dragon_Right_Head
  $C749,$06 Return if the head can't move any further to the right.
  $C74F,$02 The head has #N$10 pixel lines.
  $C751,$02 Jump to #R$C71A.

b $C753 Sub-Game Data: Moscow
@ $C753 label=Moscow_Data
D $C753 The settings for the Moscow sub-game. Copied by #R$908B.
N $C753 #PUSHS #UDGTABLE { #LOCATION($8EE1)(moscow) } UDGTABLE# #POPS
W $C753,$02 Tile map: #R$C8EA.
W $C755,$02 Tile graphics: #R$C86A.
W $C757,$02 Attribute map: #R$C96F.
W $C759,$02 Palette: #R$C9D4.
  $C75B,$01 Header and footer attribute: #COLOUR(#PEEK(#PC)).
W $C75C,$02 Collision map: #R$C9C0.
W $C75E,$02 Rubbish sprite.
@ $C760 label=Moscow_SubGame
W $C760,$02 Location subgame routine.
@ $C762 label=Moscow_SetUp
W $C762,$02 Initialisation routine.
W $C764,$02 Trashman's starting position.
W $C766,$02 Message for bumping into someone.
  $C768,$02 Running costs (in BCD).
  $C76A,$02 Cash earned for each piece of rubbish (in BCD).
  $C76C,$03 Points earned for each piece of rubbish (in BCD).
  $C76F,$02 Fine for bumping into someone (in BCD).
  $C771,$01 Number of pieces of rubbish.
W $C772,$02 First character.
W $C774,$02 Character sprites.
W $C776,$02 Falling rubbish.
W $C778,$02 Falling rubbish sprites.
W $C77A,$02 First position where falling rubbish can land.
  $C77C,$01 Mask for the random delay between falling rubbish.
  $C77D,$01 Attribute for Trashman.
  $C77E,$01 Number of frames between moves for Trashman.

c $C77F Initialise: Moscow
@ $C77F label=Initialise_Moscow
D $C77F Places the four characters for the Moscow sub-game.
  $C77F,$03 Point #REGhl at the position of the first character: #R$7AC4.
  $C782,$05 Set the attribute to #INK($00), using *#R$99AA.
  $C787,$03 Set a counter in #REGb for #N$04 characters, who all start by facing
. down (#REGc).
N $C78A Place one character at a time.
@ $C78A label=Initialise_Moscow_Loop
  $C78A,$04 Point #REGix at the active character, using *#R$99E3.
  $C78E,$06 Write the position to the character.
  $C794,$03 Write the direction to the character's frame.
  $C797,$03 Use the counter as the character's delay, so they don't all turn at
. once.
  $C79A,$02 Stash the position, the counter and the direction on the stack.
  $C79C,$03 Point #REGhl at the active character, using *#R$99E3.
  $C79F,$03 Call #R$9439.
  $C7A2,$03 Call #R$9929.
N $C7A5 Move on to the next character, who starts one cell to the right.
  $C7A5,$0A Add #N($0038,$04,$04) to *#R$99E3.
  $C7AF,$02 Restore the counter, the direction and the position from the stack.
  $C7B1,$02 Move the position one cell to the right.
  $C7B3,$02 Decrease the character counter by one and loop back to #R$C78A until
. it is zero.
  $C7B5,$01 Return.

c $C7B6 Handler: Moscow
@ $C7B6 label=Handler_Moscow
D $C7B6 The characters in Moscow follow Trashman, who is deported if one of them
. catches up.
  $C7B6,$03 Call #R$C854.
  $C7B9,$0A Return unless *#R$7207 is either #N$02 or #N$04.
N $C7C3 Move to the next character, going back to the start after the last one.
@ $C7C3 label=Moscow_Character_Next
  $C7C3,$07 Point #REGhl at the character #N($0038,$04,$04) bytes after
. *#R$99E3.
  $C7CA,$05 Jump to #R$C7D2 if this isn't past the last character.
  $C7CF,$03 Go back to the first character: #R$7320(#N$7320).
N $C7D2 Make this the active character, then see what it's doing.
@ $C7D2 label=Moscow_Character_Move
  $C7D2,$03 Write #REGhl to *#R$99E3.
  $C7D5,$03 Call #R$9439.
  $C7D8,$04 Point #REGix at the active character, using *#R$99E3.
  $C7DC,$06 Jump to #R$C7E9 if the character isn't in the middle of a step.
  $C7E2,$04 Finish the step.
  $C7E6,$03 Jump to #R$9926.
N $C7E9 Is it time to turn?
@ $C7E9 label=Moscow_Character_CheckTurn
  $C7E9,$05 Decrease the delay by one and jump to #R$C80A if it is not zero.
  $C7EE,$03 Call #R$97D7.
  $C7F1,$02 Compare the vertical distance with the horizontal distance.
  $C7F3,$01 Start with the horizontal direction.
  $C7F4,$02 Jump to #R$C7F7 if the horizontal distance is higher.
  $C7F6,$01 Use the vertical direction instead.
N $C7F7 #REGa is now the direction with the longer distance to Trashman.
@ $C7F7 label=Moscow_Character_Face
  $C7F7,$05 Jump to #R$C801 if the character isn't already facing this way.
  $C7FC,$03 Call #R$C846.
  $C7FF,$02 Jump to #R$C80A.
N $C801 Turn towards Trashman.
@ $C801 label=Moscow_Character_Turn
  $C801,$03 Write the new direction to the character's frame.
  $C804,$03 Call #R$C846.
  $C807,$03 Jump to #R$9926.
N $C80A Take a step forward, if there is nothing in the way.
@ $C80A label=Moscow_Character_Step
  $C80A,$06 Fetch the position of the character.
  $C810,$03 Call #R$9375.
  $C813,$02,b$01 Keep only bits 0 and 5-6.
  $C815,$02 Jump to #R$C824 if something is in the way.
  $C817,$06 Write the new position to the character.
  $C81D,$04 Set the "taking a step" bit in the character's frame.
  $C821,$03 Jump to #R$9926.
N $C824 Something is in the way. Was it Trashman?
N $C824 See #POKE(not_deported_from_moscow,Not Deported From Moscow).
@ $C824 label=Moscow_Character_Blocked
  $C824,$04 Jump to #R$C832 if it wasn't Trashman.
  $C828,$05 Set bit 2 ("Deported From Russia") of *#R$EFFA.
  $C82D,$04 Restore the stack pointer from *#R$99AE, to leave the sub-game.
  $C831,$01 Return.
N $C832 Choose the other direction which leads to Trashman.
@ $C832 label=Moscow_Character_GoAround
  $C832,$03 Call #R$97D7.
  $C835,$03 Fetch the frame of the character.
  $C838,$01 Compare it with the horizontal direction.
  $C839,$01 Start with the horizontal direction.
  $C83A,$02 Jump to #R$C83D if the character wasn't already facing that way.
  $C83C,$01 Use the vertical direction instead.
N $C83D #REGa is now the direction which the character wasn't already facing.
@ $C83D label=Moscow_Character_SetDirection
  $C83D,$03 Write the direction to the character's frame.
  $C840,$03 Call #R$C846.
  $C843,$03 Jump to #R$9926.
N $C846 Set a random delay before the character turns again.
@ $C846 label=Moscow_Character_SetDelay
  $C846,$03 Call #R$9619.
  $C849,$02,b$01 Keep only bits 0-1.
  $C84B,$01 Add one, so that it's never zero.
  $C84C,$07 Write this to the character's delay.
  $C853,$01 Return.
N $C854 Handle the rubbish which falls from the top of the playarea.
@ $C854 label=Handler_Moscow_FallingRubbish
  $C854,$05 Set the attribute to #INK($00), using *#R$99AA.
  $C859,$03 Call #R$980E.
  $C85C,$03 Call #R$98AB.
  $C85F,$02 Set the high byte of the starting position.
  $C861,$01 Fetch the column.
  $C862,$02,b$01 Set bits 6-7, to start from the top row of the playarea.
  $C864,$01 Store the low byte of the starting position in #REGc.
  $C865,$03 Call #R$98F2.
  $C868,$01 Return.

t $C869 Messaging: Moscow Greeting
@ $C869 label=Messaging_Moscow_Greeting
D $C869 This is only a space, as bumping into someone in Moscow means being
. deported.
  $C869,$01

b $C86A Graphics: Moscow Tiles
@ $C86A label=Graphics_Moscow_Tiles
D $C86A The tiles which the map at #R$C8EA is made from.
  $C86A,$08 #UDG(#PC)
L $C86A,$08,$10

b $C8EA Moscow Tile Map
@ $C8EA label=Moscow_TileMap
D $C8EA Unpacked by #R$90A2.
  $C8EA,$84,$08
  $C96E,$01 Terminator.

b $C96F Moscow Attribute Map
@ $C96F label=Moscow_AttributeMap
D $C96F Unpacked by #R$90FC.
  $C96F,$50,$08
  $C9BF,$01 Terminator.

b $C9C0 Moscow Collision Map
@ $C9C0 label=Moscow_CollisionMap
D $C9C0 Unpacked by #R$9194.
  $C9C0,$13,$08
  $C9D3,$01 Terminator.

b $C9D4 Moscow Palette
@ $C9D4 label=Moscow_Palette
D $C9D4 The attributes used by #R$C96F.
  $C9D4,$01 #COLOUR(#PEEK(#PC)).
L $C9D4,$01,$09

b $C9DD Sub-Game Data: Alice Springs
@ $C9DD label=AliceSprings_Data
D $C9DD The settings for the Alice Springs sub-game. Copied by #R$908B.
N $C9DD #PUSHS #UDGTABLE { #LOCATION($8F48)(alice-springs) } UDGTABLE# #POPS
W $C9DD,$02 Tile map: #R$CE4E.
W $C9DF,$02 Tile graphics: #R$CE16.
W $C9E1,$02 Attribute map: #R$CF12.
W $C9E3,$02 Palette: #R$CF0F.
  $C9E5,$01 Header and footer attribute: #COLOUR(#PEEK(#PC)).
W $C9E6,$02 Collision map: #R$CF5B.
W $C9E8,$02 Rubbish sprite.
@ $C9EA label=AliceSprings_SubGame
W $C9EA,$02 Location subgame routine.
@ $C9EC label=AliceSprings_SetUp
W $C9EC,$02 Initialisation routine.
W $C9EE,$02 Trashman's starting position.
W $C9F0,$02 Message for bumping into someone.
  $C9F2,$02 Running costs (in BCD).
  $C9F4,$02 Cash earned for each piece of rubbish (in BCD).
  $C9F6,$03 Points earned for each piece of rubbish (in BCD).
  $C9F9,$02 Fine for bumping into someone (in BCD).
  $C9FB,$01 Number of pieces of rubbish.
W $C9FC,$02 First character.
W $C9FE,$02 Character sprites.
W $CA00,$02 Falling rubbish (not used).
W $CA02,$02 Falling rubbish sprites (not used).
W $CA04,$02 First position where falling rubbish can land (not used).
  $CA06,$01 Mask for the random delay between falling rubbish.
  $CA07,$01 Attribute for Trashman.
  $CA08,$01 Number of frames between moves for Trashman.

c $CA09 Initialise: Alice Springs
@ $CA09 label=Initialise_AliceSprings
D $CA09 Sets up the sheep pens, #N$10 sheep and #N$08 shearers.
N $CA09 Change the flags for the pens. The flags are described at #R$6000.
  $CA09,$05 Make the first cell solid to everyone.
  $CA0E,$02 Set a counter in #REGc for #N$06 rows.
  $CA10,$04 Move to the next cell.
N $CA14 There are four pens next to each other in every row.
@ $CA14 label=Initialise_AliceSprings_Row
  $CA14,$02 Set a counter in #REGb for the four pens.
N $CA16 Set the flags for this row of one pen.
@ $CA16 label=Initialise_AliceSprings_Pen
  $CA16,$01 Stash the counters on the stack.
  $CA17,$02 Each pen is five cells wide.
N $CA19 The sheep can walk about inside the pen, but Trashman can't.
@ $CA19 label=Initialise_AliceSprings_PenCell
  $CA19,$02 Make the cell solid to Trashman only.
  $CA1B,$01 Move to the next cell.
  $CA1C,$02 Decrease the cell counter by one and loop back to #R$CA19 until it
. is zero.
  $CA1E,$06 Make the two cells between the pens solid to everyone but Trashman.
  $CA24,$01 Restore the counters from the stack.
  $CA25,$02 Decrease the pen counter by one and loop back to #R$CA16 until it is
. zero.
  $CA27,$06 Make the next two cells solid to Trashman only.
  $CA2D,$06 Make the edges solid to everyone.
  $CA33,$03 Decrease the row counter by one and jump to #R$CA14 until it is
. zero.
N $CA36 Do the same for the first row below the playarea.
  $CA36,$02 Set a counter in #REGc for the four pens.
N $CA38 Set the flags below one pen.
@ $CA38 label=Initialise_AliceSprings_LastRow
  $CA38,$02 Each pen is five cells wide.
N $CA3A Set the flags of one cell at a time.
@ $CA3A label=Initialise_AliceSprings_LastRowCell
  $CA3A,$02 Make the cell solid to Trashman only.
  $CA3C,$01 Move to the next cell.
  $CA3D,$02 Decrease the cell counter by one and loop back to #R$CA3A until it
. is zero.
  $CA3F,$06 Make the two cells between the pens solid to everyone.
  $CA45,$03 Decrease the pen counter by one and jump to #R$CA38 until it is
. zero.
  $CA48,$02 Set a counter in #REGb for the last #N$23 cells.
N $CA4A Nothing is allowed to use the rest of the cells.
@ $CA4A label=Initialise_AliceSprings_LastCells
  $CA4A,$02 Make the cell solid to everyone.
  $CA4C,$01 Move to the next cell.
  $CA4D,$02 Decrease the cell counter by one and loop back to #R$CA4A until it
. is zero.
N $CA4F Share the sheep out between the four pens.
  $CA4F,$03 Point #REGhl at the position of the first sheep.
  $CA52,$02 Set a counter in #REGc for four sheep in each pen.
  $CA54,$02 Set the first column.
  $CA56,$03 Each sheep uses #N($0038,$04,$04) bytes.
N $CA59 Put one row of sheep into the pens.
@ $CA59 label=Initialise_AliceSprings_Sheep
  $CA59,$02 Set a counter in #REGb for the four pens.
  $CA5B,$01 Stash the column on the stack.
N $CA5C There is one sheep in this row of each pen.
@ $CA5C label=Initialise_AliceSprings_Sheep_Loop
  $CA5C,$01 Write the column of the sheep.
  $CA5D,$02 Move to the next pen.
  $CA5F,$01 Move to the next sheep.
  $CA60,$02 Decrease the pen counter by one and loop back to #R$CA5C until it is
. zero.
  $CA62,$01 Restore the column from the stack.
  $CA63,$02 Move one cell to the right.
  $CA65,$03 Decrease the sheep counter by one and jump to #R$CA59 until it is
. zero.
N $CA68 Draw two shearers for each of the pens.
  $CA68,$05 Set the attribute to #INK($07), using *#R$99AA.
  $CA6D,$02 Set a counter in #REGb for the four pens.
  $CA6F,$03 Set the position of the first shearer.
  $CA72,$04 Point #REGix at the first shearer (#R$75C0(#N$75C0)).
N $CA76 Set up two shearers for each pen.
@ $CA76 label=Initialise_AliceSprings_Shearers
  $CA76,$01 Stash the pen counter on the stack.
  $CA77,$03 Call #R$CAA1.
  $CA7A,$04 Move two cells to the right.
  $CA7E,$05 Move to the next shearer.
  $CA83,$03 Call #R$CAA1.
  $CA86,$04 Move five cells to the right.
  $CA8A,$05 Move to the next shearer.
  $CA8F,$01 Restore the pen counter from the stack.
  $CA90,$02 Decrease the pen counter by one and loop back to #R$CA76 until it is
. zero.
  $CA92,$07 Write #R$7240 (the first sheep) to *#R$723B.
  $CA99,$07 Write #R$75C0(#N$75C0) (the first shearer) to *#R$7239.
  $CAA0,$01 Return.
N $CAA1 Set up one shearer. #REGhl holds the position, and #REGix points to the
. shearer.
@ $CAA1 label=AliceSprings_PlaceShearer
  $CAA1,$06 Write the position.
  $CAA7,$04 Write the frame: facing down.
  $CAAB,$04 Set the state to "walking to the pen".
  $CAAF,$04 Write the shearer pointer to *#R$99E3.
  $CAB3,$09 Point *#R$99B8 at the sprite cells of the shearer.
  $CABC,$01 Stash the position on the stack.
  $CABD,$03 Call #R$9929.
  $CAC0,$04 Restore the shearer pointer from *#R$99E3.
  $CAC4,$01 Restore the position from the stack.
  $CAC5,$01 Return.

t $CAC6 Messaging: Alice Springs Greeting
@ $CAC6 label=Messaging_AliceSprings_Greeting
D $CAC6 Displayed for a short while in the Alice Springs sub-game, by #R$9634.
  $CAC6,$11,$10:$01
. #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(greeting-alice-springs)

c $CAD7 Handler: Sheep
@ $CAD7 label=Handler_Sheep
D $CAD7 Moves one sheep each frame. The state of a sheep is:
. #TABLE(default,centre,centre)
. { =h State | =h Meaning }
. { #N$00 | Waiting to enter the pen }
. { #N$80 | Wandering in the pen }
. { #N$81 | Caught by a shearer }
. TABLE#
N $CAD7 Move to the next sheep, going back to the start after the last one.
  $CAD7,$07 Point #REGhl at the sheep #N($0038,$04,$04) bytes after *#R$723B.
  $CADE,$05 Jump to #R$CAE6 if this isn't past the last sheep.
  $CAE3,$03 Go back to the first sheep: #R$7240.
N $CAE6 Make this the active sheep, then see what it's doing.
@ $CAE6 label=Handler_Sheep_Move
  $CAE6,$03 Write #REGhl to *#R$723B.
  $CAE9,$04 Point #REGix at the active sheep, using *#R$723B.
  $CAED,$05 Jump to #R$CB1F if this sheep isn't waiting to enter.
N $CAF2 Bring the sheep in from the bottom of the pen.
  $CAF2,$03 Call #R$9439.
  $CAF5,$04 Set the high byte of the position.
  $CAF9,$03 Fetch the low byte of the position.
  $CAFC,$02,b$01 Keep only bits 1-5 (the column).
  $CAFE,$02,b$01 Set bit 7, to start from the second row below the playarea.
  $CB00,$04 Write the low byte of the position.
  $CB04,$05 Write the frame: facing up, and taking a step.
  $CB09,$04 Write #N$01 as the delay before it turns.
  $CB0D,$02 Set the high byte of the position.
  $CB0F,$03 Call #R$9378.
  $CB12,$02,b$01 Keep only bits 1 and 5-6.
  $CB14,$01 Return if something is in the way.
  $CB15,$04 Set the state to "wandering in the pen".
  $CB19,$03 Write the new position (the high byte doesn't change).
  $CB1C,$03 Jump to #R$CDFA.
N $CB1F Leave the sheep alone if it has been caught.
@ $CB1F label=Sheep_Wander
  $CB1F,$03 Return if the sheep isn't wandering in the pen.
  $CB22,$03 Call #R$9439.
  $CB25,$06 Jump to #R$CB32 if it isn't in the middle of a step.
  $CB2B,$04 Finish the step.
  $CB2F,$03 Jump to #R$CDDE.
N $CB32 Take a step forward, if there is nothing in the way.
@ $CB32 label=Sheep_Step
  $CB32,$05 Decrease the delay by one and jump to #R$CB51 if it is now zero.
  $CB37,$06 Fetch the position.
  $CB3D,$03 Call #R$9375.
  $CB40,$02,b$01 Keep only bits 1 and 5-6.
  $CB42,$02 Jump to #R$CB51 if something is in the way.
  $CB44,$06 Write the new position.
  $CB4A,$04 Set the "taking a step" bit in the frame.
  $CB4E,$03 Jump to #R$CDDE.
N $CB51 Turn the sheep. It runs away from Trashman if they are close enough.
@ $CB51 label=Sheep_Turn
  $CB51,$03 Call #R$97D7.
  $CB54,$05 Jump to #R$CB72 if Trashman is more than #N$07 cells away
. vertically.
  $CB59,$03 Jump to #R$CB72 if Trashman is more than #N$07 cells away
. horizontally.
  $CB5C,$03 Fetch the frame.
  $CB5F,$02,b$01 Keep only bits 3-4 (the direction).
  $CB61,$03 Jump to #R$CB6C if it is facing Trashman vertically.
  $CB64,$01 Fetch the vertical direction to Trashman.
  $CB65,$02,b$01 Use the opposite direction.
  $CB67,$03 Call #R$CB7F, which only returns if something is in the way.
  $CB6A,$02 Jump to #R$CB72.
N $CB6C Run away horizontally instead.
@ $CB6C label=Sheep_Turn_Horizontal
  $CB6C,$01 Fetch the horizontal direction to Trashman.
  $CB6D,$02,b$01 Use the opposite direction.
  $CB6F,$03 Call #R$CB7F, which only returns if something is in the way.
N $CB72 Choose a random direction instead.
@ $CB72 label=Sheep_Turn_Random
  $CB72,$03 Call #R$9619.
  $CB75,$04 Point #REGix at the active sheep, using *#R$723B.
  $CB79,$02,b$01 Keep only bits 3-4, for a random direction.
  $CB7B,$03 Call #R$CB7F.
  $CB7E,$01 Return.
N $CB7F Move the sheep in this direction, if there is nothing in the way. #REGa
. holds the direction.
@ $CB7F label=Sheep_TryDirection
  $CB7F,$01 Stash the direction on the stack.
  $CB80,$06 Fetch the position.
  $CB86,$03 Call #R$9378.
  $CB89,$02,b$01 Keep only bits 1 and 5-6.
  $CB8B,$01 Restore the direction from the stack.
  $CB8C,$01 Return if something is in the way.
  $CB8D,$06 Write the new position.
  $CB93,$01 Discard the return address.
  $CB94,$03 Fetch the random number from *#R$99A5.
  $CB97,$02,b$01 Keep only bits 0-1.
  $CB99,$02 Jump to #R$CB9C if the number is not zero.
  $CB9B,$01 Use #N$01 instead.
N $CB9C Take a step in the new direction.
@ $CB9C label=Sheep_SetDirection
  $CB9C,$03 Write the delay before it turns again.
  $CB9F,$05 Write the frame, with the "taking a step" bit set.
  $CBA4,$03 Jump to #R$CDDE.

c $CBA7 Handler: Alice Springs
@ $CBA7 label=Handler_AliceSprings
D $CBA7 Moves one shearer each frame. The state of a shearer is:
. #TABLE(default,centre,centre)
. { =h State | =h Meaning }
. { #N$00 | Walking to the pen }
. { #N$01 | Waiting at the gate for a sheep }
. { #N$02 | Leading a sheep out of the pen }
. { #N$03 | Taking the sheep back to the wall }
. { #N$04 | Shearing the sheep }
. { #N$05 | Finished shearing }
. TABLE#
  $CBA7,$03 Call #R$CAD7.
N $CBAA Move to the next shearer, going back to the start after the last one.
  $CBAA,$07 Point #REGhl at the shearer #N($0048,$04,$04) bytes after *#R$7239.
  $CBB1,$05 Jump to #R$CBB9 if this isn't past the last shearer.
  $CBB6,$03 Go back to the first shearer: #R$75C0(#N$75C0).
N $CBB9 Make this the active shearer, then see what they are doing.
@ $CBB9 label=Shearer_CheckState
  $CBB9,$03 Write #REGhl to *#R$7239.
  $CBBC,$04 Point #REGix at the active shearer, using *#R$7239.
  $CBC0,$05 Jump to #R$CBE3 if the state is "walking to the pen".
  $CBC5,$05 Jump to #R$CC5E if the state is "waiting at the gate".
  $CBCA,$05 Jump to #R$CCBA if the state is "leading a sheep".
  $CBCF,$05 Jump to #R$CD19 if the state is "taking the sheep back".
  $CBD4,$05 Jump to #R$CD6E if the state is "shearing the sheep".
  $CBD9,$05 Jump to #R$CDBD if the state is "finished shearing".
  $CBDE,$04 This should never happen, but leave the sub-game if it does.
  $CBE2,$01 Return.
N $CBE3 State #N($00): walk down to the pen.
@ $CBE3 label=Shearer_WalkToPen
  $CBE3,$03 Call #R$9439.
  $CBE6,$06 Jump to #R$CBF3 if they aren't in the middle of a step.
  $CBEC,$04 Finish the step.
  $CBF0,$03 Jump to #R$CDEC.
N $CBF3 Has the shearer reached the gate?
@ $CBF3 label=Shearer_WalkToPen_Step
  $CBF3,$06 Fetch the position.
  $CBF9,$03 Call #R$9375.
  $CBFC,$02,b$01 Keep only bits 1 and 6.
  $CBFE,$02 Jump to #R$CC0E if nothing is in the way.
  $CC00,$02,b$01 Keep only bit 1.
  $CC02,$02 Jump to #R$CC1B if this is the fence.
  $CC04,$05 It's Trashman, so set bit 4 ("bumped into a character") of *#R$7200.
  $CC09,$04 Stand still.
  $CC0D,$01 Return.
N $CC0E Take a step forward.
@ $CC0E label=Shearer_WalkToPen_Move
  $CC0E,$06 Write the new position.
  $CC14,$04 Set the "taking a step" bit in the frame.
  $CC18,$03 Jump to #R$CDEC.
N $CC1B Open the gate, which is to the left of the shearer.
@ $CC1B label=Shearer_OpenGate
  $CC1B,$04 Set the state to "waiting at the gate".
  $CC1F,$11 Point #REGhl at the priority of the background cell with the gate.
N $CC30 #REGhl now points to the gate, so change how it looks.
@ $CC30 label=Shearer_OpenGate_Draw
  $CC30,$06 Keep the cell address, using two unused bytes in the sprite cells.
  $CC36,$03 Use the graphic for the open gate: #R$CE3E(#N$CE42).
  $CC39,$02 Stop the top of the gate from hiding a sprite.
  $CC3B,$05 Write its new attribute, #COLOUR$64.
  $CC40,$04 Move to the cell below.
  $CC44,$02 Stop the bottom of the gate from hiding a sprite.
  $CC46,$04 Write its new graphic address.
N $CC4A Redraw the gate.
@ $CC4A label=Redraw_Gate
  $CC4A,$08 Point #REGhl at the position to the left of the shearer.
  $CC52,$01 Stash the position on the stack.
  $CC53,$03 Call #R$9914.
  $CC56,$01 Restore the position from the stack.
  $CC57,$04 Move down one row.
  $CC5B,$03 Jump to #R$9914.
N $CC5E State #N($01): wait for a sheep to walk up to the gate.
@ $CC5E label=Shearer_WaitForSheep
  $CC5E,$0A Point #REGhl at the position just inside the gate.
  $CC68,$01 Move the position to #REGde.
  $CC69,$02 Set a counter in #REGb for #N$10 sheep.
  $CC6B,$04 Point #REGix at the first sheep (#R$7240).
N $CC6F Look for a sheep which has come up to the gate.
@ $CC6F label=Shearer_WaitForSheep_Loop
  $CC6F,$01 Stash the sheep counter on the stack.
  $CC70,$0B Jump to #R$CC84 if the sheep is at this position.
  $CC7B,$05 Move to the next sheep.
  $CC80,$01 Restore the sheep counter from the stack.
  $CC81,$02 Decrease the sheep counter by one and loop back to #R$CC6F until it
. is zero.
  $CC83,$01 Return.
N $CC84 There is a sheep at the gate, so catch it.
@ $CC84 label=Shearer_CatchSheep
  $CC84,$01 Tidy up the stack.
  $CC85,$05 Return if the sheep is in the middle of a step.
  $CC8A,$02 Stash the sheep pointer on the stack.
  $CC8C,$03 Copy the sheep pointer to #REGhl (using the stack).
  $CC8F,$03 Call #R$9439.
  $CC92,$04 Write the frame: facing up, and taking a step.
  $CC96,$04 Set the state of the sheep to "caught by a shearer".
  $CC9A,$0D Move the sheep up one row.
N $CCA7 Draw the sheep at its new position. The shearer doesn't move this time.
@ $CCA7 label=Shearer_CatchSheep_Draw
  $CCA7,$03 Call #R$CDDE.
  $CCAA,$04 Point #REGix at the active shearer, using *#R$7239.
  $CCAE,$01 Restore the sheep pointer from the stack.
  $CCAF,$06 Keep the sheep pointer, using two unused bytes in the sprite cells.
  $CCB5,$04 Set the state of the shearer to "leading a sheep".
  $CCB9,$01 Return.
N $CCBA State #N($02): bring the sheep out through the gate.
@ $CCBA label=Shearer_LeadSheep
  $CCBA,$09 Fetch the sheep pointer.
  $CCC3,$03 Call #R$9439.
  $CCC6,$06 Jump to #R$CCD3 if the sheep isn't in the middle of a step.
  $CCCC,$04 Finish the step.
  $CCD0,$03 Jump to #R$CDDE.
N $CCD3 The sheep is out of the pen, unless Trashman is in the way.
@ $CCD3 label=Shearer_TakeSheep
  $CCD3,$06 Fetch the position of the sheep.
  $CCD9,$03 Call #R$9375.
  $CCDC,$04 Jump to #R$CD56 if Trashman is in the way.
  $CCE0,$03 Call #R$CE08.
N $CCE3 Close the gate.
  $CCE3,$04 Point #REGix at the active shearer, using *#R$7239.
  $CCE7,$06 Fetch the address of the background cell with the gate.
  $CCED,$02 Restore the priority of the top of the gate.
  $CCEF,$05 Restore its attribute, #COLOUR$44.
  $CCF4,$04 Move to the cell below.
  $CCF8,$03 Use the graphic for the closed gate: #R$CE3E.
  $CCFB,$02 Restore the priority of the bottom of the gate.
  $CCFD,$04 Restore its graphic address.
  $CD01,$03 Call #R$CC4A.
N $CD04 From here, the shearer's own sprite includes the sheep.
  $CD04,$03 Point #REGhl at the active shearer, using *#R$7239.
  $CD07,$04 Point #REGix at the active shearer, using *#R$7239.
  $CD0B,$03 Call #R$9439.
  $CD0E,$04 Write the frame: facing up.
  $CD12,$04 Set the state to "taking the sheep back".
  $CD16,$03 Jump to #R$CDEC.
N $CD19 State #N($03): walk back up to the wall.
@ $CD19 label=Shearer_ReturnToWall
  $CD19,$03 Call #R$9439.
  $CD1C,$06 Jump to #R$CD2F if they aren't in the middle of a step.
  $CD22,$06 Jump to #R$CD5F if they have reached the wall.
  $CD28,$04 Finish the step.
  $CD2C,$03 Jump to #R$CDEC.
N $CD2F This sprite is two cells wide, so check both of the cells above it.
@ $CD2F label=Shearer_ReturnToWall_Step
  $CD2F,$02 They are walking up.
  $CD31,$06 Fetch the position.
  $CD37,$03 Call #R$9378.
  $CD3A,$02,b$01 Keep only bits 1, 4 and 6.
  $CD3C,$02 Jump to #R$CD56 if something is in the way.
  $CD3E,$01 Stash the new position on the stack.
  $CD3F,$05 Fetch the flags for the cell to the left.
  $CD44,$02,b$01 Keep only bits 1, 4 and 6.
  $CD46,$01 Restore the new position from the stack.
  $CD47,$02 Jump to #R$CD56 if something is in the way.
  $CD49,$06 Write the new position.
  $CD4F,$04 Write the frame: facing up, and taking a step.
  $CD53,$03 Jump to #R$CDEC.
N $CD56 Something is in the way. Is it Trashman?
@ $CD56 label=Shearer_Blocked
  $CD56,$03 Return if not.
  $CD59,$05 Set bit 4 ("bumped into a character") of *#R$7200.
  $CD5E,$01 Return.
N $CD5F They have reached the wall, so the shearing can begin.
@ $CD5F label=Shearer_StartShearing
  $CD5F,$04 Set the state to "shearing the sheep".
  $CD63,$04 Write the first shearing frame.
  $CD67,$04 Write #N$50 as the time which it takes.
  $CD6B,$03 Jump to #R$CDEC.
N $CD6E State #N($04): shear the sheep.
@ $CD6E label=Shearer_Shear
  $CD6E,$03 Call #R$9439.
  $CD71,$05 Decrease the time by one and jump to #R$CD87 if it is now zero.
  $CD76,$03 Fetch the time left.
  $CD79,$02,b$01 Keep only bits 0-1.
  $CD7B,$01 Return, unless this is one time in every four.
  $CD7C,$03 Fetch the frame.
  $CD7F,$02,b$01 Switch to the other shearing frame.
  $CD81,$03 Write the new frame.
  $CD84,$03 Jump to #R$CDEC.
N $CD87 The sheep is done, so drop the wool to the left of the shearer.
@ $CD87 label=Shearer_DropWool
  $CD87,$04 Stash *#R$99B8 on the stack.
  $CD8B,$08 Point #REGhl at the position to the left of the shearer.
  $CD93,$03 Call #R$9768.
  $CD96,$04 Restore *#R$99B8 from the stack.
  $CD9A,$04 Point #REGix at the active shearer, using *#R$7239.
  $CD9E,$04 Write the frame: holding the sheep.
  $CDA2,$04 Set the state to "finished shearing".
  $CDA6,$04 Write #N$02 as the delay.
  $CDAA,$08 Jump to #R$CDEC if *#R$99AC is lower than #N($10), as this sheep
. won't be needed again.
  $CDB2,$08 Set the state of the sheep to "waiting to enter the pen".
  $CDBA,$03 Jump to #R$CDEC.
N $CDBD State #N($05): let the sheep go.
@ $CDBD label=Shearer_Finish
  $CDBD,$04 Decrease the delay by one, and return if it is not zero.
  $CDC1,$03 Call #R$9439.
  $CDC4,$06 Jump to #R$CDD4 if both frames have been shown.
  $CDCA,$04 Write #N$02 as the delay.
  $CDCE,$04 Switch to the second frame.
  $CDD2,$02 Jump to #R$CDEC.
N $CDD4 Go back for another sheep.
@ $CDD4 label=Shearer_StartAgain
  $CDD4,$04 Set the state to "walking to the pen".
  $CDD8,$04 Write the frame: facing down.
  $CDDC,$02 Jump to #R$CDEC.
N $CDDE Move a sheep. #REGix points to the sheep.
@ $CDDE label=Redraw_Sheep
  $CDDE,$04 Make the sheep the active character, using *#R$99E3.
  $CDE2,$07 Write #R$CF79 to *#R$99E5.
  $CDE9,$03 Jump to #R$9926.
N $CDEC Move a shearer. #REGix points to the shearer.
@ $CDEC label=Redraw_Shearer
  $CDEC,$04 Make the shearer the active character, using *#R$99E3.
  $CDF0,$07 Write #R$CFC0 to *#R$99E5.
  $CDF7,$03 Jump to #R$9926.
N $CDFA Draw a sheep which isn't on the screen yet. #REGix points to the sheep.
@ $CDFA label=Draw_Sheep
  $CDFA,$04 Make the sheep the active character, using *#R$99E3.
  $CDFE,$07 Write #R$CF79 to *#R$99E5.
  $CE05,$03 Jump to #R$9929.
N $CE08 Erase a sheep. #REGix points to the sheep.
@ $CE08 label=Erase_Sheep
  $CE08,$04 Make the sheep the active character, using *#R$99E3.
  $CE0C,$07 Write #R$CF79 to *#R$99E5.
  $CE13,$03 Jump to #R$9942.

b $CE16 Graphics: Alice Springs Tiles
@ $CE16 label=Graphics_AliceSprings_Tiles
D $CE16 The tiles which the map at #R$CE4E is made from, including the open gate
. used by #R$CBA7.
  $CE16,$08 #UDG(#PC)
L $CE16,$08,$07

b $CE4E Alice Springs Tile Map
@ $CE4E label=AliceSprings_TileMap
D $CE4E Unpacked by #R$90A2.
  $CE4E,$C0,$08
  $CF0E,$01 Terminator.

b $CF0F Alice Springs Palette
@ $CF0F label=AliceSprings_Palette
D $CF0F The attributes used by #R$CF12.
  $CF0F,$01 #COLOUR(#PEEK(#PC)).
L $CF0F,$01,$03

b $CF12 Alice Springs Attribute Map
@ $CF12 label=AliceSprings_AttributeMap
D $CF12 Unpacked by #R$90FC.
  $CF12,$48,$08
  $CF5A,$01 Terminator.

b $CF5B Alice Springs Collision Map
@ $CF5B label=AliceSprings_CollisionMap
D $CF5B Unpacked by #R$9194.
  $CF5B,$1D,$08
  $CF78,$01 Terminator.

b $CF79 Sheep Sprites
@ $CF79 label=Sheep_Sprites
D $CF79 The sprite definitions for the sheep. The tiles are at #R$D00F.
W $CF79,$02 Graphics address.
  $CF7B,$02 Width and height.
W $CF7D,$04,$02 Flags and priority address, and the offset.
L $CF79,$08,$08
N $CFB9 Flags and priorities.
  $CFB9,$07

b $CFC0 Shearer Sprites
@ $CFC0 label=Shearer_Sprites
D $CFC0 The sprite definitions for the shearers. The tiles are at #R$D09F.
W $CFC0,$02 Graphics address.
  $CFC2,$02 Width and height.
W $CFC4,$04,$02 Flags and priority address, and the offset.
L $CFC0,$08,$08
N $D000 Flags and priorities.
  $D000,$0F

b $D00F Graphics: Sheep
@ $D00F label=Graphics_Sheep
D $D00F The tiles for the sheep, from the definitions at #R$CF79. They are moved
. by #R$CAD7.
N $D00F Facing right.
  $D00F,$10,$08 #UDGARRAY$02,$38($D00F-$D017-$08)(sheep-1)
N $D01F Facing right, taking a step.
  $D01F,$10,$08 #UDGARRAY$02,$38($D01F-$D027-$08)(sheep-5)
N $D02F Facing down.
  $D02F,$18,$08 #UDGARRAY$01,$38($D02F-$D03F-$08)(sheep-2)
N $D047 Facing down, taking a step.
  $D047,$10,$08 #UDGARRAY$01,$38($D047-$D04F-$08)(sheep-6)
N $D057 Facing left.
  $D057,$10,$08 #UDGARRAY$02,$38($D057-$D05F-$08)(sheep-3)
N $D067 Facing left, taking a step.
  $D067,$10,$08 #UDGARRAY$02,$38($D067-$D06F-$08)(sheep-7)
N $D077 Facing up.
  $D077,$18,$08 #UDGARRAY$01,$38($D077-$D087-$08)(sheep-4)
N $D08F Facing up, taking a step.
  $D08F,$10,$08 #UDGARRAY$01,$38($D08F-$D097-$08)(sheep-8)

b $D09F Graphics: Shearers
@ $D09F label=Graphics_Shearers
D $D09F The tiles for the shearers in Alice Springs.
N $D09F The assembled sprites, from the definitions at #R$CFC0.
. #UDGTABLE(default,centre,centre,centre,centre)
. { =h Shearing | =h Walking | =h Finished | =h With Sheep }
. { #UDGARRAY$02,$38($D09F;$D0B7;$D0A7;$D0BF;$D0AF;$D0C7)(shearer-1)
. | #UDGARRAY$01,$38($D0FF-$D10F-$08)(shearer-2)
. | #UDGARRAY$02,$38($D167;$D17F;$D16F;$D187;$D177;$D18F)(shearer-3)
. | #UDGARRAY$02,$38($D167;$D17F;$D16F;$D187;$D177;$D18F)(shearer-4) }
. { #UDGARRAY$02,$38($D0CF;$D0E7;$D0D7;$D0EF;$D0DF;$D0F7)(shearer-5)
. | #UDGARRAY$01,$38($D117-$D12F-$08)(shearer-6)
. | #UDGARRAY$02,$38($D137;$D14F;$D13F;$D157;$D147;$D15F)(shearer-7)
. | #UDGARRAY$02,$38($D197;$D1B7;$D19F;$D1BF;$D1A7;$D1C7;$D1AF;$D1CF)(shear-8) }
. UDGTABLE#
  $D09F,$08 #UDG(#PC)
L $D09F,$08,$27,$02

b $D1D7 Graphics: Alice Springs Rubbish
@ $D1D7 label=Graphics_AliceSprings_Rubbish
D $D1D7 The rubbish for the Alice Springs sub-game.
W $D1D7,$02 Graphics address.
  $D1D9,$02 Width and height.
W $D1DB,$04,$02 Flags and priority address, and the offset.
  $D1DF,$01 Flags and priority.
  $D1E0,$08 #UDGARRAY$01,$38($D1E0)(rubbish-alice-springs)

b $D1E8 Sub-Game Data: Samoa
@ $D1E8 label=Samoa_Data
D $D1E8 The settings for the Samoa sub-game. Copied by #R$908B.
N $D1E8 #PUSHS #UDGTABLE { #LOCATION($8F67)(samoa) } UDGTABLE# #POPS
W $D1E8,$02 Tile map: #R$D312.
W $D1EA,$02 Tile graphics: #R$D2C2.
W $D1EC,$02 Attribute map: #R$D45C.
W $D1EE,$02 Palette: #R$D455.
  $D1F0,$01 Header and footer attribute: #COLOUR(#PEEK(#PC)).
W $D1F1,$02 Collision map: #R$D223.
W $D1F3,$02 Rubbish sprite.
@ $D1F5 label=Samoa_SubGame
W $D1F5,$02 Location subgame routine.
@ $D1F7 label=Samoa_SetUp
W $D1F7,$02 Initialisation routine.
W $D1F9,$02 Trashman's starting position.
W $D1FB,$02 Message for bumping into someone.
  $D1FD,$02 Running costs (in BCD).
  $D1FF,$02 Cash earned for each piece of rubbish (in BCD).
  $D201,$03 Points earned for each piece of rubbish (in BCD).
  $D204,$02 Fine for bumping into someone (in BCD).
  $D206,$01 Number of pieces of rubbish.
W $D207,$02 First character.
W $D209,$02 Character sprites (not used).
W $D20B,$02 Falling rubbish.
W $D20D,$02 Falling rubbish sprites.
W $D20F,$02 First position where falling rubbish can land.
  $D211,$01 Mask for the random delay between falling rubbish.
  $D212,$01 Attribute for Trashman.
  $D213,$01 Number of frames between moves for Trashman.

c $D214 Initialise: Samoa
@ $D214 label=Initialise_Samoa
D $D214 There is nothing to set up for the Samoa sub-game.
  $D214,$01 Return.

t $D215 Messaging: Samoa Greeting
@ $D215 label=Messaging_Samoa_Greeting
D $D215 Displayed when a coconut lands on Trashman in the Samoa sub-game, by
. #R$9634.
  $D215,$0E,$0D:$01
. #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(greeting-samoa)

b $D223 Samoa Collision Map
@ $D223 label=Samoa_CollisionMap
D $D223 Unpacked by #R$9194.
  $D223,$9E,$08
  $D2C1,$01 Terminator.

b $D2C2 Graphics: Samoa Tiles
@ $D2C2 label=Graphics_Samoa_Tiles
D $D2C2 The tiles which the map at #R$D312 is made from.
  $D2C2,$08 #UDG(#PC)
L $D2C2,$08,$0A

b $D312 Samoa Tile Map
@ $D312 label=Samoa_TileMap
D $D312 Unpacked by #R$90A2.
  $D312,$0142,$08
  $D454,$01 Terminator.

b $D455 Samoa Palette
@ $D455 label=Samoa_Palette
D $D455 The attributes used by #R$D45C.
  $D455,$01 #COLOUR(#PEEK(#PC)).
L $D455,$01,$07

b $D45C Samoa Attribute Map
@ $D45C label=Samoa_AttributeMap
D $D45C Unpacked by #R$90FC.
  $D45C,$014F,$08
  $D5AB,$01 Terminator.

c $D5AC Handler: Samoa
@ $D5AC label=Handler_Samoa
D $D5AC Coconuts fall from the trees. One which lands on Trashman's head makes
. Trashman unsteady for a while.
  $D5AC,$05 Set the attribute to #INK($02), using *#R$99AA.
N $D5B1 Play tones for as long as Trashman is unsteady.
N $D5B1 #HTML(#AUDIO0(unsteady.wav)(#INCLUDE(Unsteady)))
  $D5B1,$07 Move the lowest four bits of *#R$7238 into bits 4-7.
  $D5B8,$02,b$01 Keep only bits 4-7.
  $D5BA,$05 Merge them into *#R$EFFF, to request the tones.
  $D5BF,$03 Call #R$D615.
N $D5C2 Hide the coconut while it's still in front of the leaves.
@ $D5C2 label=Samoa_CheckHidden
  $D5C2,$07 Jump to #R$D5E0 if *#R$72FF is not zero, as it's already in view.
  $D5C9,$09 Use the blank graphics at #R$7300 for both of the sprite cells.
  $D5D2,$03 Fetch the attribute of the lower sprite cell.
  $D5D5,$02,b$01 Keep only bits 3-5 (the PAPER).
  $D5D7,$03 Return if the PAPER is #INK($04), as these are the leaves.
  $D5DA,$05 Write #N$01 to *#R$72FF.
  $D5DF,$01 Return.
N $D5E0 Has the coconut landed on Trashman?
@ $D5E0 label=Samoa_CheckHit
  $D5E0,$06 Return if nothing is falling.
  $D5E6,$03 Fetch Trashman's frame from *#R$7206.
  $D5E9,$02 Test if Trashman is bending down.
  $D5EB,$03 Set #REGde to minus #N($0080,$04,$04), as the head is two rows up.
  $D5EE,$02 Jump to #R$D5FE if Trashman isn't bending down.
  $D5F0,$02 Move the direction into bits 1-2.
  $D5F2,$02,b$01 Keep only bits 0-2.
  $D5F4,$0A Fetch the distance to the head from #R$D675.
N $D5FE #REGde is now the distance from Trashman's position to their head.
@ $D5FE label=Samoa_CheckHit_Compare
  $D5FE,$04 Point #REGhl at the position of Trashman's head.
  $D602,$08 Return if the coconut isn't at this position.
  $D60A,$05 Write #N$32 to *#R$7238.
  $D60F,$05 Set bit 4 ("bumped into a character") of *#R$7200.
  $D614,$01 Return.
N $D615 Move the coconut, or launch another one.
@ $D615 label=Samoa_Coconut
  $D615,$03 Call #R$980E.
  $D618,$03 Call #R$98AB.
  $D61B,$01 Store the number of pixels to fall in #REGb.
  $D61C,$05 Write #N$00 to *#R$72FF.
N $D621 Only launch it if it would land close to Trashman.
  $D621,$07 Subtract Trashman's position from where the coconut will land.
  $D628,$01 Add one to the high byte, so that it should be #N$00 or #N$01.
  $D629,$01 Fetch the column.
  $D62A,$02,b$01 Set bits 6-7, to start from the top row of the playarea.
  $D62C,$01 Store the low byte of the starting position in #REGc.
  $D62D,$01 Store the number of pixels to fall in #REGe.
  $D62E,$05 Jump to #R$D644 if it's too many rows away.
  $D633,$03 Add four columns to the distance.
  $D636,$02,b$01 Keep only bits 0-5.
  $D638,$04 Jump to #R$D644 if it's too many columns away.
  $D63C,$02 Set the high byte of the starting position.
  $D63E,$03 Call #R$98F2.
  $D641,$03 Jump to #R$D5C2.
N $D644 Try again on the next frame.
@ $D644 label=Samoa_Coconut_Retry
  $D644,$05 Write #N$01 as the delay.
  $D649,$01 Return.

b $D64A Graphics: Samoa Rubbish
@ $D64A label=Graphics_Samoa_Rubbish
D $D64A The rubbish for the Samoa sub-game.
N $D64A The version for falling rubbish is two cells tall, so that it can be
. scrolled down.
W $D64A,$02 Graphics address.
  $D64C,$02 Width and height.
W $D64E,$04,$02 Flags and priority address, and the offset.
  $D652,$08 #UDG(#PC)
  $D65A,$08 #UDGARRAY$01,$38($D65A)(rubbish-samoa)
  $D662,$08 #UDG(#PC)
  $D66A,$02 Flags and priorities.
N $D66C The version for rubbish on the ground is a single cell.
@ $D66C label=Samoa_RubbishSprite
W $D66C,$02 Graphics address.
  $D66E,$02 Width and height.
W $D670,$04,$02 Flags and priority address, and the offset.
  $D674,$01 Flags and priority.

b $D675 Samoa Head Offsets
@ $D675 label=Samoa_HeadOffsets
D $D675 The distance from Trashman's position to their head while they are
. bending down, for each direction. See #R$D5AC.
W $D675,$08,$02

b $D67D Sub-Game Data: Benares
@ $D67D label=Benares_Data
D $D67D The settings for the Benares sub-game. Copied by #R$908B.
N $D67D #PUSHS #UDGTABLE { #LOCATION($8F14)(benares) } UDGTABLE# #POPS
W $D67D,$02 Tile map: #R$D99F.
W $D67F,$02 Tile graphics: #R$D91F.
W $D681,$02 Attribute map: #R$DA16.
W $D683,$02 Palette: #R$DA10.
  $D685,$01 Header and footer attribute: #COLOUR(#PEEK(#PC)).
W $D686,$02 Collision map: #R$DA60.
W $D688,$02 Rubbish sprite.
@ $D68A label=Benares_SubGame
W $D68A,$02 Location subgame routine.
@ $D68C label=Benares_SetUp
W $D68C,$02 Initialisation routine.
W $D68E,$02 Trashman's starting position.
W $D690,$02 Message for bumping into someone.
  $D692,$02 Running costs (in BCD).
  $D694,$02 Cash earned for each piece of rubbish (in BCD).
  $D696,$03 Points earned for each piece of rubbish (in BCD).
  $D699,$02 Fine for bumping into someone (in BCD).
  $D69B,$01 Number of pieces of rubbish.
W $D69C,$02 First character.
W $D69E,$02 Character sprites.
W $D6A0,$02 Falling rubbish (not used).
W $D6A2,$02 Falling rubbish sprites (not used).
W $D6A4,$02 First position where falling rubbish can land (not used).
  $D6A6,$01 Mask for the random delay between falling rubbish.
  $D6A7,$01 Attribute for Trashman.
  $D6A8,$01 Number of frames between moves for Trashman.

c $D6A9 Initialise: Benares
@ $D6A9 label=Initialise_Benares
D $D6A9 Sets the priorities at the bottom of the playarea, so that the bathers
. are hidden more as they get deeper into the river.
  $D6A9,$03 Point #REGhl at the last playarea row, column #N$01.
  $D6AC,$03 Set the distance from a priority to the flags in the row above.
  $D6AF,$02 Set a counter in #REGb for #N$1E columns.
N $D6B1 Set the priorities for each column, working up from the last row.
@ $D6B1 label=Initialise_Benares_Column
  $D6B1,$01 Stash the column counter on the stack.
  $D6B2,$02 Set a counter in #REGb for five rows.
  $D6B4,$02 Start with a priority of #N$04.
  $D6B6,$01 Stash the cell address on the stack.
N $D6B7 Work up the column, one cell at a time.
@ $D6B7 label=Initialise_Benares_Row
  $D6B7,$02 Test if this cell is solid to Trashman.
  $D6B9,$01 Move to the priority of the cell.
  $D6BA,$02 Jump to #R$D6C1 if it's solid, to keep the same priority.
  $D6BC,$04 Jump to #R$D6C1 if the priority is already #N$02.
  $D6C0,$01 Decrease the priority by one.
N $D6C1 Either the same priority as the cell below, or one lower.
@ $D6C1 label=Initialise_Benares_Write
  $D6C1,$01 Write the priority to the cell.
  $D6C2,$01 Move up one row.
  $D6C3,$02 Decrease the row counter by one and loop back to #R$D6B7 until it is
. zero.
  $D6C5,$01 Restore the cell address from the stack.
  $D6C6,$04 Move to the next column.
  $D6CA,$01 Restore the column counter from the stack.
  $D6CB,$02 Decrease the column counter by one and loop back to #R$D6B1 until it
. is zero.
  $D6CD,$01 Return.

t $D6CE Messaging: Benares Greeting
@ $D6CE label=Messaging_Benares_Greeting
D $D6CE Displayed for a short while in the Benares sub-game, by #R$9634.
  $D6CE,$14,$13:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(greeting-benares)

c $D6E2 Handler: Benares
@ $D6E2 label=Handler_Benares
D $D6E2 The bathers walk to the river, take off their clothes, bathe, and then
. come back for them. Their clothes are the rubbish. The lower bits of a
. bather's state are:
. #TABLE(default,centre,centre)
. { =h State | =h Meaning }
. { #N$00 | Walking along the top }
. { #N$01 | Walking down to the river }
. { #N$02 | Undressed, and going into the river }
. { #N$03 | Going back to find some clothes }
. { #N$04 | Dressed, and leaving }
. TABLE#
. Bit 7 is set while the bather is moving. No more than #N$08 can move at once,
. so they wait for a turn between each state.
  $D6E2,$06 Return if *#R$7207 is zero.
N $D6E8 Move to the next bather, going back to the start after the last one.
  $D6E8,$06 Point #REGhl at the active bather, using *#R$99E3, and set #REGde to
. the length of each bather's data (#N($0038,$04,$04) bytes).
N $D6EE Come back here if this bather has to wait.
@ $D6EE label=Benares_Bather_Next
  $D6EE,$01 Move to the next bather.
  $D6EF,$05 Jump to #R$D6F7 if this isn't past the last bather.
  $D6F4,$03 Go back to the first bather: #R$7240.
N $D6F7 Make this the active bather, then see what they are doing.
@ $D6F7 label=Benares_Bather_Check
  $D6F7,$03 Write #REGhl to *#R$99E3.
  $D6FA,$05 Jump to #R$D78F if this bather is already moving.
  $D6FF,$07 Jump to #R$D6EE if #N$08 bathers are already moving.
  $D706,$04 Increase the number of moving bathers by one.
  $D70A,$02 Start moving this bather.
  $D70C,$03 Call #R$9439.
  $D70F,$04 Point #REGix at the active bather, using *#R$99E3.
  $D713,$07 Jump to #R$D761 if the bather is already on the playarea.
N $D71A Bring in a new bather from the left or the right.
  $D71A,$03 Call #R$9619.
  $D71D,$01 Keep a copy of the random number in #REGe.
  $D71E,$02 Set #REGd to #N($40), the length of one row.
  $D720,$02,b$01 Keep only bit 6, to choose between two rows.
  $D722,$01 Add one more row.
  $D723,$02 Face right, and take a step.
  $D725,$04 Jump to #R$D72D to start from the left.
  $D729,$02 Start from the right.
  $D72B,$02 Face left, and take a step.
N $D72D Set up the bather at the chosen edge.
@ $D72D label=Benares_Bather_Enter
  $D72D,$04 Point #REGix at the active bather, using *#R$99E3.
  $D731,$01 Store the low byte of the position in #REGl.
  $D732,$01 Fetch the random number.
  $D733,$02,b$01 Keep only bits 0-3.
  $D735,$05 Add #N$06 and write it as the distance to walk.
  $D73A,$01 Fetch the random number.
  $D73B,$02,b$01 Keep only bit 0.
  $D73D,$04 Write either #INK$01 or #INK$02 as the bather's attribute, using an
. unused byte in the sprite cell.
  $D741,$03 Write the attribute to *#R$99AA.
  $D744,$01 Fetch the frame.
  $D745,$02 Set the high byte of the position.
  $D747,$03 Call #R$9378.
  $D74A,$06 Write the position.
  $D750,$03 Write the frame.
  $D753,$02,b$01 Keep only bits 1 and 5-6.
  $D755,$03 Jump to #R$9929 if nothing is in the way.
  $D758,$04 Decrease the number of moving bathers by one.
  $D75C,$04 Mark this bather as not in use.
  $D760,$01 Return.
N $D761 Carry on with a bather which was waiting for a turn.
@ $D761 label=Benares_Bather_Resume
  $D761,$07 Write the bather's attribute to *#R$99AA.
  $D768,$04 Clear the distance to walk.
  $D76C,$04 Jump to #R$D777 if the bather isn't undressed.
  $D770,$04 Write the frame: facing down.
  $D774,$03 Jump to #R$9926.
N $D777 Is the bather going back?
@ $D777 label=Benares_Bather_Resume_Back
  $D777,$04 Jump to #R$D782 if not.
  $D77B,$04 Write the frame: facing up.
  $D77F,$03 Jump to #R$9926.
N $D782 Is the bather leaving?
@ $D782 label=Benares_Bather_Resume_Leave
  $D782,$04 Jump to #R$D78D if not.
  $D786,$04 Write the frame: facing up.
  $D78A,$03 Jump to #R$9926.
N $D78D This should never happen.
@ $D78D label=Benares_Bather_Resume_Unknown
  $D78D,$01 Discard the return address.
  $D78E,$01 Return.
N $D78F Move this bather.
@ $D78F label=Benares_Bather_Move
  $D78F,$03 Call #R$9439.
  $D792,$04 Point #REGix at the active bather, using *#R$99E3.
  $D796,$06 Write the bather's attribute to *#R$99AA.
  $D79C,$06 Jump to #R$D809 if they aren't in the middle of a step.
  $D7A2,$06 Fetch the position.
  $D7A8,$03 Call #R$9604.
  $D7AB,$02 Jump to #R$D7B8 if they are still on the playarea.
  $D7AD,$04 Decrease the number of moving bathers by one.
  $D7B1,$04 Mark this bather as not in use.
  $D7B5,$03 Jump to #R$9942.
N $D7B8 Finish the step.
@ $D7B8 label=Benares_Bather_FinishStep
  $D7B8,$04 Clear the "taking a step" bit from the frame.
  $D7BC,$08 Jump to #R$9926 unless the bather is going back for some clothes.
  $D7C4,$0A Fetch the flags for this position.
  $D7CE,$02,b$01 Keep only bits 1 and 4-6.
  $D7D0,$05 Jump to #R$9926 if there are no clothes here.
N $D7D5 The bather gets dressed. They don't have to be the same clothes.
  $D7D5,$04 Write the frame for getting dressed.
  $D7D9,$04 Set the state to "dressed", and wait for a turn.
  $D7DD,$06 Decrease *#R$99AD by one and jump to #R$D7F5 if it is now zero.
  $D7E3,$06 Fetch the position.
N $D7E9 The player isn't paid for these clothes, so make sure that the "rubbish
. collected" bit isn't left set (unless it was set already).
  $D7E9,$03 Fetch Trashman's state from *#R$7200.
  $D7EC,$02,b$01 Keep only bit 0.
  $D7EE,$02 Jump to #R$D7FF if it wasn't set.
  $D7F0,$03 Call #R$939D.
  $D7F3,$02 Jump to #R$D858.
N $D7F5 There is no rubbish left, so this location is complete.
@ $D7F5 label=Benares_Complete
  $D7F5,$04 Restore the stack pointer from *#R$99AE, to leave the sub-game.
  $D7F9,$05 Set bit 0 ("Location Cleaned Up") of *#R$EFFA.
  $D7FE,$01 Return.
N $D7FF Remove the clothes without paying the player.
@ $D7FF label=Benares_RemoveClothes
  $D7FF,$03 Call #R$939D.
  $D802,$05 Reset bit 0 of *#R$7200.
  $D807,$02 Jump to #R$D858.
N $D809 Start the next step.
@ $D809 label=Benares_Bather_StartStep
  $D809,$04 Set the "taking a step" bit in the frame.
  $D80D,$07 Jump to #R$D833 if they aren't walking along the top.
  $D814,$03 Fetch the frame.
  $D817,$03 Call #R$D8AE, which only returns if they can't go any further.
  $D81A,$03 Call #R$9619.
  $D81D,$02,b$01 Keep only bits 0-2.
  $D81F,$02 Add #N$03.
  $D821,$04 Point #REGix at the active bather, using *#R$99E3.
  $D825,$03 Write it as the distance to walk down.
  $D828,$04 Write the frame: facing down.
  $D82C,$04 Set the state to "walking down to the river".
  $D830,$03 Jump to #R$9926.
N $D833 Are they walking down to the river?
@ $D833 label=Benares_Bather_ToRiver
  $D833,$04 Jump to #R$D864 if not.
  $D837,$02 Face down, and take a step.
  $D839,$03 Call #R$D8AE, which only returns if they can't go any further.
  $D83C,$02 Jump to #R$D85F if something is in the way.
N $D83E This is far enough, so take off the clothes.
  $D83E,$04 Set the state to "undressed", and wait for a turn.
  $D842,$04 Write the frame for getting undressed.
  $D846,$05 Set the attribute to #INK($00), using *#R$99AA.
  $D84B,$03 Call #R$994D.
  $D84E,$04 Point #REGix at the active bather, using *#R$99E3.
  $D852,$06 Write the bather's attribute to *#R$99AA.
N $D858 Stop moving this bather, so that another one can have a turn.
@ $D858 label=Benares_Bather_Stop
  $D858,$04 Decrease the number of moving bathers by one.
  $D85C,$03 Jump to #R$9926.
N $D85F Find a way around.
@ $D85F label=Benares_Bather_ToRiver_Blocked
  $D85F,$02 They want to go down.
  $D861,$03 Jump to #R$D8D6.
N $D864 Are they going into the river?
@ $D864 label=Benares_Bather_IntoRiver
  $D864,$04 Jump to #R$D883 if not.
  $D868,$02 Face down, and take a step.
  $D86A,$03 Call #R$D8AE, which only returns if they can't go any further.
  $D86D,$07 Jump to #R$D87E if they aren't in the river yet.
  $D874,$04 Clear the "taking a step" bit from the frame.
  $D878,$04 Set the state to "going back", and wait for a turn.
  $D87C,$02 Jump to #R$D858.
N $D87E Find a way around.
@ $D87E label=Benares_Bather_IntoRiver_Blocked
  $D87E,$02 They want to go down.
  $D880,$03 Jump to #R$D8D6.
N $D883 Are they going back to find some clothes?
@ $D883 label=Benares_Bather_GoBack
  $D883,$04 Jump to #R$D89E if not.
  $D887,$02 Face up, and take a step.
  $D889,$03 Call #R$D8AE, which only returns if they can't go any further.
  $D88C,$04 Jump to #R$D895 if there are some clothes in the way.
  $D890,$02 They want to go up.
  $D892,$03 Jump to #R$D8D6.
N $D895 Step onto the clothes.
@ $D895 label=Benares_Bather_FoundClothes
  $D895,$06 Write the new position.
  $D89B,$03 Jump to #R$9926.
N $D89E Are they leaving?
@ $D89E label=Benares_Bather_Leave
  $D89E,$04 Jump to #R$D8AC if not.
  $D8A2,$02 Face up, and take a step.
  $D8A4,$03 Call #R$D8AE, which only returns if they can't go any further.
  $D8A7,$02 They want to go up.
  $D8A9,$03 Jump to #R$D8D6.
N $D8AC This should never happen.
@ $D8AC label=Benares_Bather_Unknown
  $D8AC,$01 Discard the return address.
  $D8AD,$01 Return.
N $D8AE Take a step in this direction, if there is nothing in the way. #REGa
. holds the frame, which includes the direction. If this returns, either #REGa
. holds what was in the way, or the carry flag is set as they have walked far
. enough.
@ $D8AE label=Benares_TryDirection
  $D8AE,$01 Stash the frame on the stack.
  $D8AF,$06 Fetch the position.
  $D8B5,$03 Call #R$9378.
  $D8B8,$02,b$01 Keep only bits 1 and 4-6.
  $D8BA,$01 Restore the frame from the stack.
  $D8BB,$02 Jump to #R$D8CB if nothing is in the way.
N $D8BD Is Trashman in the way?
@ $D8BD label=Benares_CheckTrashman
  $D8BD,$03 Return if not.
  $D8C0,$0A Set bit 4 ("bumped into a character") of *#R$7200.
  $D8CA,$01 Return.
N $D8CB Nothing is in the way.
@ $D8CB label=Benares_TryDirection_Clear
  $D8CB,$03 Write the new frame.
  $D8CE,$05 Decrease the distance to walk by one, and return with the carry flag
. set if it is now zero.
  $D8D3,$01 Discard the return address.
  $D8D4,$02 Jump to #R$D8F7.
N $D8D6 Find a way around something. #REGa holds the frame for the direction
. they want to go in.
@ $D8D6 label=Benares_GoAround
  $D8D6,$03 Are they facing this way already?
  $D8D9,$03 Fetch the current frame.
  $D8DC,$02 Jump to #R$D8E9 if not, as they are already going around it.
  $D8DE,$03 Call #R$9619.
  $D8E1,$02,b$01 Keep only bit 4, for either right or left.
  $D8E3,$02,b$01 Set bit 5, to take a step.
  $D8E5,$04 Point #REGix at the active bather, using *#R$99E3.
N $D8E9 See if the bather can go this way.
@ $D8E9 label=Benares_GoAround_Try
  $D8E9,$06 Fetch the position.
  $D8EF,$01 Keep the frame in #REGd.
  $D8F0,$03 Call #R$9378.
  $D8F3,$02,b$01 Keep only bits 1 and 4-6.
  $D8F5,$02 Jump to #R$D903 if something is in the way.
N $D8F7 There is nothing in the way, so take the step.
@ $D8F7 label=Benares_Step
  $D8F7,$03 Write the new frame.
  $D8FA,$06 Write the new position.
  $D900,$03 Jump to #R$9926.
N $D903 Try the opposite direction.
@ $D903 label=Benares_GoAround_Opposite
  $D903,$03 Call #R$D8BD.
  $D906,$01 Fetch the frame.
  $D907,$02,b$01 Use the opposite direction.
  $D909,$01 Keep the new frame in #REGd.
  $D90A,$06 Fetch the position.
  $D910,$03 Call #R$9378.
  $D913,$02,b$01 Keep only bits 1 and 4-6.
  $D915,$02 Jump to #R$D8F7 if nothing is in the way.
  $D917,$03 Call #R$D8BD.
  $D91A,$04 Stand still.
  $D91E,$01 Return.

b $D91F Graphics: Benares Tiles
@ $D91F label=Graphics_Benares_Tiles
D $D91F The tiles which the map at #R$D99F is made from.
  $D91F,$08 #UDG(#PC)
L $D91F,$08,$10

b $D99F Benares Tile Map
@ $D99F label=Benares_TileMap
D $D99F Unpacked by #R$90A2.
  $D99F,$70,$08
  $DA0F,$01 Terminator.

b $DA10 Benares Palette
@ $DA10 label=Benares_Palette
D $DA10 The attributes used by #R$DA16.
  $DA10,$01 #COLOUR(#PEEK(#PC)).
L $DA10,$01,$06

b $DA16 Benares Attribute Map
@ $DA16 label=Benares_AttributeMap
D $DA16 Unpacked by #R$90FC.
  $DA16,$49,$08
  $DA5F,$01 Terminator.

b $DA60 Benares Collision Map
@ $DA60 label=Benares_CollisionMap
D $DA60 Unpacked by #R$9194.
  $DA60,$27,$08
  $DA87,$01 Terminator.

b $DA88 Chichen Itza Tourists
@ $DA88 label=ChichenItza_Tourists
D $DA88 The sprites which each tourist can use. See #R$DAE2.
W $DA88,$08,$02

b $DA90 Sub-Game Data: Chichen Itza
@ $DA90 label=ChichenItza_Data
D $DA90 The settings for the Chichen Itza sub-game. Copied by #R$908B.
N $DA90 #PUSHS #UDGTABLE { #LOCATION($8F7E)(chichen-itza) } UDGTABLE# #POPS
W $DA90,$02 Tile map: #R$DC78.
W $DA92,$02 Tile graphics: #R$DC28.
W $DA94,$02 Attribute map: #R$DD31.
W $DA96,$02 Palette: #R$DD2C.
  $DA98,$01 Header and footer attribute: #COLOUR(#PEEK(#PC)).
W $DA99,$02 Collision map: #R$DDCA.
W $DA9B,$02 Rubbish sprite.
@ $DA9D label=ChichenItza_SubGame
W $DA9D,$02 Location subgame routine.
@ $DA9F label=ChichenItza_SetUp
W $DA9F,$02 Initialisation routine.
W $DAA1,$02 Trashman's starting position.
W $DAA3,$02 Message for bumping into someone.
  $DAA5,$02 Running costs (in BCD).
  $DAA7,$02 Cash earned for each piece of rubbish (in BCD).
  $DAA9,$03 Points earned for each piece of rubbish (in BCD).
  $DAAC,$02 Fine for bumping into someone (in BCD).
  $DAAE,$01 Number of pieces of rubbish.
W $DAAF,$02 First character.
W $DAB1,$02 Character sprites.
W $DAB3,$02 Falling rubbish (not used).
W $DAB5,$02 Falling rubbish sprites (not used).
W $DAB7,$02 First position where falling rubbish can land (not used).
  $DAB9,$01 Mask for the random delay between falling rubbish.
  $DABA,$01 Attribute for Trashman.
  $DABB,$01 Number of frames between moves for Trashman.

c $DABC Initialise: Chichen Itza
@ $DABC label=Initialise_ChichenItza
D $DABC Sets up the Chichen Itza sub-game, by giving four of the cells the
. highest priority.
  $DABC,$0E Write #N$07 to: #LIST
. { *#R$6000(#N$65C5) }
. { *#R$6000(#N$6685) }
. { *#R$6000(#N$6985) }
. { *#R$6000(#N$6A45) }
. LIST#
  $DACA,$01 Return.

t $DACB Messaging: Chichen Itza Greeting
@ $DACB label=Messaging_ChichenItza_Greeting
D $DACB Displayed for a short while in the Chichen Itza sub-game, by #R$9634.
  $DACB,$17,$16:$01
. #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(greeting-chichen-itza)

c $DAE2 Handler: Chichen Itza
@ $DAE2 label=Handler_ChichenItza
D $DAE2 The delay byte of each tourist also holds what they look like; bit 0 is
. their attribute and bits 1-2 are their sprites. Their state counts up to zero,
. which is when they turn.
N $DAE2 Move to the next tourist, going back to the start after the last one.
  $DAE2,$07 Point #REGhl at the tourist #N($0038,$04,$04) bytes after *#R$99E3.
  $DAE9,$05 Jump to #R$DAF1 if this isn't past the last tourist.
  $DAEE,$03 Go back to the first tourist: #R$6000(#N$7260).
N $DAF1 Make this the active tourist, then see what they are doing.
@ $DAF1 label=Tourist_Check
  $DAF1,$03 Write #REGhl to *#R$99E3.
  $DAF4,$05 Jump to #R$DBA7 if this tourist isn't in use.
  $DAF9,$04 Point #REGix at the active tourist, using *#R$99E3.
  $DAFD,$08 Decrease the delay in bits 3-7 by one.
  $DB05,$02,b$01 Keep only bits 3-7.
  $DB07,$02 Jump to #R$DAE2 if they are still waiting, to move someone else
. instead.
  $DB09,$03 Call #R$9439.
  $DB0C,$04 Reset the delay to #N$01.
  $DB10,$06 Jump to #R$DB35 if they aren't in the middle of a step.
  $DB16,$04 Finish the step.
  $DB1A,$06 Fetch the position.
  $DB20,$03 Call #R$9604.
  $DB23,$02 Jump to #R$DB2F if they are still on the playarea.
  $DB25,$04 Mark this tourist as not in use.
  $DB29,$03 Call #R$DC0C.
  $DB2C,$03 Jump to #R$9942.
N $DB2F Move the tourist.
@ $DB2F label=Tourist_Redraw
  $DB2F,$03 Call #R$DC0C.
  $DB32,$03 Jump to #R$9926.
N $DB35 Take a step forward, unless it's time to turn.
@ $DB35 label=Tourist_Step
  $DB35,$05 Increase the state by one and jump to #R$DB6A if it is now zero.
  $DB3A,$06 Fetch the position.
  $DB40,$03 Call #R$9375.
  $DB43,$02,b$01 Keep only bits 1 and 5-6.
  $DB45,$02 Jump to #R$DB6A if something is in the way.
  $DB47,$06 Write the new position.
  $DB4D,$04 Set the "taking a step" bit in the frame.
N $DB51 Drop some rubbish for one step in every sixteen.
  $DB51,$03 Call #R$9619.
  $DB54,$02,b$01 Keep only bits 0, 2 and 4-5.
  $DB56,$04 Point #REGix at the active tourist, using *#R$99E3.
  $DB5A,$02 Jump to #R$DB2F if they aren't dropping any rubbish this time.
  $DB5C,$05 Set the attribute to #INK($00), using *#R$99AA.
  $DB61,$03 Call #R$994D.
  $DB64,$04 Point #REGix at the active tourist, using *#R$99E3.
  $DB68,$02 Jump to #R$DB2F.
N $DB6A Is Trashman in the way?
@ $DB6A label=Tourist_Turn
  $DB6A,$02,b$01 Keep only bit 6.
  $DB6C,$02 Jump to #R$DB73 if not.
  $DB6E,$05 Set bit 4 ("bumped into a character") of *#R$7200.
N $DB73 Turn to face a random direction.
@ $DB73 label=Tourist_ChooseDirection
  $DB73,$03 Call #R$9619.
  $DB76,$02,b$01 Keep only bits 3-4, for a random direction.
  $DB78,$04 Point #REGix at the active tourist, using *#R$99E3.
  $DB7C,$03 Write the direction as the frame.
  $DB7F,$03 Fetch the random number from *#R$99A5.
  $DB82,$02,b$01 Set bits 3-7, to give a negative number.
  $DB84,$05 Subtract #N$03 and write it as the state.
N $DB89 Stop for a while, for one turn in every four.
  $DB89,$03 Call #R$9619.
  $DB8C,$04 Point #REGix at the active tourist, using *#R$99E3.
  $DB90,$01 Store the random number in #REGc.
  $DB91,$02,b$01 Keep only bits 6-7.
  $DB93,$02 Jump to #R$DB2F if they aren't stopping this time.
  $DB95,$03 Fetch the delay byte.
  $DB98,$02,b$01 Keep only bits 0-2 (what they look like).
  $DB9A,$01 Store this in #REGc.
  $DB9B,$03 Fetch the random number from *#R$99A5.
  $DB9E,$02,b$01 Keep only bits 3-5, for a random delay.
  $DBA0,$04 Merge the two together and write the delay byte.
  $DBA4,$03 Jump to #R$DB2F.
N $DBA7 This tourist isn't in use, so bring in a new one from a random edge.
@ $DBA7 label=Tourist_Enter
  $DBA7,$03 Call #R$9439.
N $DBAA Keep trying until there is a free place to come in from.
@ $DBAA label=Tourist_Enter_Loop
  $DBAA,$03 Call #R$9619.
  $DBAD,$04 Point #REGix at the active tourist, using *#R$99E3.
  $DBB1,$04 Jump to #R$DBF4 to use one of the sides instead.
  $DBB5,$02,b$01 Keep only bits 1-5 (the column).
  $DBB7,$02 Jump to #R$DBAA if this is the leftmost column.
  $DBB9,$04 Jump to #R$DBAA if this is the rightmost column.
  $DBBD,$02,b$01 Set bits 6-7, to start from below the playarea.
  $DBBF,$03 Store the position in #REGhl.
  $DBC2,$02 Face up.
N $DBC4 Try to bring the tourist in here.
@ $DBC4 label=Tourist_Enter_Try
  $DBC4,$06 Write the direction to both of the frames.
  $DBCA,$03 Call #R$9375.
  $DBCD,$02,b$01 Keep only bits 1 and 5-6.
  $DBCF,$02 Jump to #R$DBAA if something is in the way.
  $DBD1,$06 Write the position.
  $DBD7,$04 Fetch *#R$99A5, and keep a copy in #REGc.
  $DBDB,$02,b$01 Set bits 3-7, to give a negative number.
  $DBDD,$05 Subtract #N$03 and write it as the state.
  $DBE2,$01 Fetch the random number.
  $DBE3,$02,b$01 Keep only bits 0-2, to choose what they look like.
  $DBE5,$05 Set the delay to #N$01 and write the delay byte.
  $DBEA,$04 Set the "taking a step" bit in the frame.
  $DBEE,$03 Call #R$DC0C.
  $DBF1,$03 Jump to #R$9929.
N $DBF4 Start from the left or the right, on a random row.
@ $DBF4 label=Tourist_Enter_Side
  $DBF4,$02 Clear the high byte.
  $DBF6,$05 Start from the right, facing left.
  $DBFB,$04 Jump to #R$DC04 if the right was chosen.
  $DBFF,$05 Start from the left, facing right.
N $DC04 Use a random row on the chosen edge.
@ $DC04 label=Tourist_Enter_Row
  $DC04,$02,b$01 Keep only bits 4-7 (the row).
  $DC06,$04 Multiply it by four and add it to the position.
  $DC0A,$02 Jump to #R$DBC4.
N $DC0C Set what the tourist looks like. #REGix points to the tourist.
@ $DC0C label=Tourist_SetSprites
  $DC0C,$04 Fetch the delay byte, and keep a copy in #REGc.
  $DC10,$02,b$01 Keep only bit 0.
  $DC12,$04 Set the attribute to either #INK$01 or #INK($02), using *#R$99AA.
  $DC16,$01 Fetch the delay byte.
  $DC17,$02,b$01 Keep only bits 1-2.
  $DC19,$0E Fetch the sprites from #R$DA88 and write them to *#R$99E5.
  $DC27,$01 Return.

b $DC28 Graphics: Chichen Itza Tiles
@ $DC28 label=Graphics_ChichenItza_Tiles
D $DC28 The tiles which the map at #R$DC78 is made from.
  $DC28,$08 #UDG(#PC)
L $DC28,$08,$0A

b $DC78 Chichen Itza Tile Map
@ $DC78 label=ChichenItza_TileMap
D $DC78 Unpacked by #R$90A2.
  $DC78,$B3,$08
  $DD2B,$01 Terminator.

b $DD2C Chichen Itza Palette
@ $DD2C label=ChichenItza_Palette
D $DD2C The attributes used by #R$DD31.
  $DD2C,$01 #COLOUR(#PEEK(#PC)).
L $DD2C,$01,$05

b $DD31 Chichen Itza Attribute Map
@ $DD31 label=ChichenItza_AttributeMap
D $DD31 Unpacked by #R$90FC.
  $DD31,$98,$08
  $DDC9,$01 Terminator.

b $DDCA Chichen Itza Collision Map
@ $DDCA label=ChichenItza_CollisionMap
D $DDCA Unpacked by #R$9194.
  $DDCA,$81,$08
  $DE4B,$01 Terminator.

b $DE4C Sub-Game Data: New Orleans
@ $DE4C label=NewOrleans_Data
D $DE4C The settings for the New Orleans sub-game. Copied by #R$908B.
N $DE4C #PUSHS #UDGTABLE { #LOCATION($8F9C)(new-orleans) } UDGTABLE# #POPS
W $DE4C,$02 Tile map: #R$DFE8.
W $DE4E,$02 Tile graphics: #R$DF68.
W $DE50,$02 Attribute map: #R$E076.
W $DE52,$02 Palette: #R$E069.
  $DE54,$01 Header and footer attribute: #COLOUR(#PEEK(#PC)).
W $DE55,$02 Collision map: #R$E0DF.
W $DE57,$02 Rubbish sprite.
@ $DE59 label=NewOrleans_SubGame
W $DE59,$02 Location subgame routine.
@ $DE5B label=NewOrleans_SetUp
W $DE5B,$02 Initialisation routine.
W $DE5D,$02 Trashman's starting position.
W $DE5F,$02 Message for bumping into someone.
  $DE61,$02 Running costs (in BCD).
  $DE63,$02 Cash earned for each piece of rubbish (in BCD).
  $DE65,$03 Points earned for each piece of rubbish (in BCD).
  $DE68,$02 Fine for bumping into someone (in BCD).
  $DE6A,$01 Number of pieces of rubbish.
W $DE6B,$02 First character.
W $DE6D,$02 Character sprites.
W $DE6F,$02 Falling rubbish.
W $DE71,$02 Falling rubbish sprites.
W $DE73,$02 First position where falling rubbish can land.
  $DE75,$01 Mask for the random delay between falling rubbish.
  $DE76,$01 Attribute for Trashman.
  $DE77,$01 Number of frames between moves for Trashman.

t $DE78 Messaging: New Orleans Greeting
@ $DE78 label=Messaging_NewOrleans_Greeting
D $DE78 Displayed for a short while in the New Orleans sub-game, by #R$9634.
  $DE78,$13,$12:$01
. #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(greeting-new-orleans)

c $DE8B Initialise: New Orleans
@ $DE8B label=Initialise_NewOrleans
D $DE8B Draws the people who are watching the parade.
  $DE8B,$07 Write #N($0018,$04,$04) to *#R$926E.
  $DE92,$07 Write #R$7240 to *#R$99B8.
  $DE99,$04 Point #REGix at the list of scenery: #R$E0ED.
  $DE9D,$02 Set a counter in #REGb for #N$06 people.
  $DE9F,$03 Jump to #R$9226.
N $DEA2 Handle the rubbish which falls from the top of the playarea.
@ $DEA2 label=Handler_NewOrleans_FallingRubbish
  $DEA2,$03 Call #R$980E.
  $DEA5,$03 Call #R$98AB.
  $DEA8,$02 Set the high byte of the starting position.
  $DEAA,$04 It starts one row lower, so take #N$08 pixels off the distance.
  $DEAE,$03 Call #R$98F2.
  $DEB1,$01 Return.

c $DEB2 Handler: New Orleans
@ $DEB2 label=Handler_NewOrleans
D $DEB2 The band marches from left to right. The direction bits in the frame of
. a musician choose which instrument they are playing instead.
  $DEB2,$05 Set the attribute to #INK($00), using *#R$99AA.
  $DEB7,$03 Call #R$DEA2.
  $DEBA,$06 Return if *#R$7207 is zero.
  $DEC0,$05 Set the attribute to #INK($01), using *#R$99AA.
N $DEC5 Move two musicians each frame, by calling this routine and then falling
. into it.
  $DEC5,$03 Call #R$DEC8.
N $DEC8 Move to the next musician, going back to the start after the last one.
@ $DEC8 label=Musician_Next
  $DEC8,$07 Point #REGhl at the musician #N($0038,$04,$04) bytes after *#R$99E3.
  $DECF,$05 Jump to #R$DED7 if this isn't past the last musician.
  $DED4,$03 Go back to the first musician: #R$6000(#N$72F8).
N $DED7 Make this the active musician, then see what they are doing.
@ $DED7 label=Musician_Move
  $DED7,$03 Write #REGhl to *#R$99E3.
  $DEDA,$04 Jump to #R$DF2C if this musician isn't in use.
  $DEDE,$03 Call #R$9439.
  $DEE1,$04 Point #REGix at the active musician, using *#R$99E3.
  $DEE5,$06 Jump to #R$DEF2 if they aren't in the middle of a step.
  $DEEB,$04 Finish the step.
  $DEEF,$03 Jump to #R$9926.
N $DEF2 Has the musician reached the edge of the playarea?
@ $DEF2 label=Musician_CheckEdge
  $DEF2,$06 Fetch the position.
  $DEF8,$01 Stash the position on the stack.
  $DEF9,$04 Point #REGix at the sprites for the musicians: #R$A87F.
  $DEFD,$03 Call #R$9604.
  $DF00,$01 Restore the position from the stack.
  $DF01,$02 Jump to #R$DF0B if they are still on the playarea.
  $DF03,$05 Mark this musician as not in use.
  $DF08,$03 Jump to #R$9942.
N $DF0B Take a step to the right. #REGix is still pointing at #R$A87F, where the
. byte used for the direction is always "right".
@ $DF0B label=Musician_Step
  $DF0B,$03 Call #R$9375.
  $DF0E,$04 Point #REGix at the active musician, using *#R$99E3.
  $DF12,$02,b$01 Keep only bits 5-6.
  $DF14,$02 Jump to #R$DF23 if someone is in the way.
  $DF16,$06 Write the new position.
  $DF1C,$04 Set the "taking a step" bit in the frame.
  $DF20,$03 Jump to #R$9926.
N $DF23 Is Trashman in the way?
@ $DF23 label=Musician_Blocked
  $DF23,$02,b$01 Keep only bit 6.
  $DF25,$01 Return if not.
  $DF26,$05 Set bit 4 ("bumped into a character") of *#R$7200.
  $DF2B,$01 Return.
N $DF2C This musician isn't in use, so they might join the parade on the left.
@ $DF2C label=Musician_Enter
  $DF2C,$03 Call #R$9439.
  $DF2F,$04 Get a random number from #R$9619, and keep a copy in #REGc.
  $DF33,$02,b$01 Keep only bits 5-7 (the row).
  $DF35,$03 Return if this isn't one of the five rows in the parade.
  $DF38,$02 Store the row in #REGl, starting from column #N$01.
  $DF3A,$03 Test the lowest three bits of the random number.
  $DF3D,$01 Return if they are not all zero.
  $DF3E,$07 Double it and add #N($7C00), to give the position.
  $DF45,$04 Point #REGix at the active musician, using *#R$99E3.
  $DF49,$05 Fetch the flags of the topmost item in this cell.
  $DF4E,$02,b$01 Keep only bits 5-6.
  $DF50,$01 Return if someone is in the way.
  $DF51,$04 Mark this musician as in use.
  $DF55,$06 Write the position.
  $DF5B,$03 Fetch the random number from *#R$99A5.
  $DF5E,$02,b$01 Keep only bits 3-4, for a random instrument.
  $DF60,$02,b$01 Set bit 5, to take a step.
  $DF62,$03 Write the frame.
  $DF65,$03 Jump to #R$9929.

b $DF68 Graphics: New Orleans Tiles
@ $DF68 label=Graphics_NewOrleans_Tiles
D $DF68 The tiles which the map at #R$DFE8 is made from.
  $DF68,$08 #UDG(#PC)
L $DF68,$08,$10

b $DFE8 New Orleans Tile Map
@ $DFE8 label=NewOrleans_TileMap
D $DFE8 Unpacked by #R$90A2.
  $DFE8,$80,$08
  $E068,$01 Terminator.

b $E069 New Orleans Palette
@ $E069 label=NewOrleans_Palette
D $E069 The attributes used by #R$E076.
  $E069,$01 #COLOUR(#PEEK(#PC)).
L $E069,$01,$0D

b $E076 New Orleans Attribute Map
@ $E076 label=NewOrleans_AttributeMap
D $E076 Unpacked by #R$90FC.
  $E076,$68,$08
  $E0DE,$01 Terminator.

b $E0DF New Orleans Collision Map
@ $E0DF label=NewOrleans_CollisionMap
D $E0DF Unpacked by #R$9194.
  $E0DF,$0D,$08
  $E0EC,$01 Terminator.

b $E0ED New Orleans Scenery
@ $E0ED label=NewOrleans_Scenery
D $E0ED The scenery sprites, drawn by #R$9226.
W $E0ED,$04,$02 Sprite definition and position.
  $E0F1,$01 #COLOUR(#PEEK(#PC)).
L $E0ED,$05,$06

b $E10B Sub-Game Data: Kanyu
@ $E10B label=Kanyu_Data
D $E10B The settings for the Kanyu sub-game. Copied by #R$908B.
N $E10B #PUSHS #UDGTABLE { #LOCATION($8FB9)(kanyu) } UDGTABLE# #POPS
W $E10B,$02 Tile map: #R$E5D5.
W $E10D,$02 Tile graphics: #R$E51D.
W $E10F,$02 Attribute map: #R$E67C.
W $E111,$02 Palette: #R$E675.
  $E113,$01 Header and footer attribute: #COLOUR(#PEEK(#PC)).
W $E114,$02 Collision map: #R$E4BA.
W $E116,$02 Rubbish sprite.
@ $E118 label=Kanyu_SubGame
W $E118,$02 Location subgame routine.
@ $E11A label=Kanyu_SetUp
W $E11A,$02 Initialisation routine.
W $E11C,$02 Trashman's starting position.
W $E11E,$02 Message for bumping into someone.
  $E120,$02 Running costs (in BCD).
  $E122,$02 Cash earned for each piece of rubbish (in BCD).
  $E124,$03 Points earned for each piece of rubbish (in BCD).
  $E127,$02 Fine for bumping into someone (in BCD).
  $E129,$01 Number of pieces of rubbish.
W $E12A,$02 First character.
W $E12C,$02 Character sprites.
W $E12E,$02 Falling rubbish.
W $E130,$02 Falling rubbish sprites.
W $E132,$02 First position where falling rubbish can land.
  $E134,$01 Mask for the random delay between falling rubbish.
  $E135,$01 Attribute for Trashman.
  $E136,$01 Number of frames between moves for Trashman.

c $E137 Initialise: Kanyu
@ $E137 label=Initialise_Kanyu
D $E137 Sets up the Kanyu sub-game.
  $E137,$06 Write #R$79D6(#N$79D6) to *#R$6000(#N$74E4).
  $E13D,$05 Write #N$01 to *#R$723A.
  $E142,$03 Point #REGhl at the state of this character: #R$74E0(#N$74E0).
  $E145,$02 Write #N$32 to *#REGhl.
  $E147,$03 Call #R$9439.
  $E14A,$03 Call #R$9929.
  $E14D,$07 Write #R$7240 to *#R$99B8.
  $E154,$07 Write #N($0040,$04,$04) to *#R$926E.
  $E15B,$04 Point #REGix at the list of scenery: #R$E32F.
  $E15F,$02 Set a counter in #REGb for #N$04 sprites.
  $E161,$03 Call #R$9226.
  $E164,$07 Write #N($0010,$04,$04) to *#R$926E.
  $E16B,$02 Set a counter in #REGb for #N$05 sprites.
  $E16D,$03 Call #R$9226.
  $E170,$07 Write #N($0008,$04,$04) to *#R$926E.
  $E177,$02 Set a counter in #REGb for #N$06 sprites.
  $E179,$03 Call #R$9226.
  $E17C,$07 Write #N($0048,$04,$04) to *#R$926E.
  $E183,$02 Set a counter in #REGb for #N$01 sprite.
  $E185,$03 Call #R$9226.
  $E188,$07 Write #N($0030,$04,$04) to *#R$926E.
  $E18F,$02 Set a counter in #REGb for #N$04 sprites.
  $E191,$03 Jump to #R$9226.

c $E194 Handler: Kanyu
@ $E194 label=Handler_Kanyu
D $E194 Four of the people throw rubbish into the air, and raise their arms when
. they do. They are the last four sprites in #R$E32F, starting at
. #R$7408(#N$7408).
  $E194,$05 Set the attribute to #INK($00), using *#R$99AA.
  $E199,$03 Call #R$E2F2.
  $E19C,$03 Call #R$E259.
N $E19F Is it time for someone to lower their arms?
  $E19F,$08 Jump to #R$E1D8 if *#R$723B is zero, as nobody has their arms
. raised.
  $E1A7,$03 Decrease *#R$723B by one and jump to #R$E1D8 if it is not zero.
  $E1AA,$03 Point #REGhl at the position of the first person's arms:
. #R$E2D4(#N$E2D8).
  $E1AD,$03 Set a counter in #REGb for the four people, and #REGc to the length
. of a table entry.
  $E1B0,$04 Point #REGix at the first person (#R$7408(#N$7408)).
  $E1B4,$03 Each person uses #N($0030,$04,$04) bytes.
N $E1B7 Only one person lowers their arms each time.
@ $E1B7 label=Kanyu_LowerArms_Loop
  $E1B7,$01 Stash the counter on the stack.
  $E1B8,$06 Jump to #R$E1C8 if this person has their arms raised.
  $E1BE,$03 Move to the next table entry.
  $E1C1,$02 Move to the next person.
  $E1C3,$01 Restore the counter from the stack.
  $E1C4,$02 Decrease the counter by one and loop back to #R$E1B7 until it is
. zero.
  $E1C6,$02 Jump to #R$E1D8.
N $E1C8 Lower their arms.
@ $E1C8 label=Kanyu_LowerArms
  $E1C8,$01 Restore the counter from the stack.
  $E1C9,$02 Decrease the counter by one and jump to #R$E1CC if this isn't the
. last person.
  $E1CB,$01 Skip over the unused table entry.
N $E1CC #REGhl now points to the table entry for this person.
@ $E1CC label=Kanyu_LowerArms_Draw
  $E1CC,$03 The graphic for the right arm is #N($0018,$04,$04) bytes after the
. left one.
  $E1CF,$03 Fetch the position of their arms.
  $E1D2,$03 Use the graphic for their arms being down: #R$E43E.
  $E1D5,$03 Call #R$E23A.
N $E1D8 Move the falling rubbish, or launch another piece.
@ $E1D8 label=Kanyu_FallingRubbish
  $E1D8,$03 Call #R$980E.
  $E1DB,$03 Call #R$98AB.
  $E1DE,$01 Store the number of pixels to fall in #REGb.
N $E1DF It has to land below one of the four people.
  $E1DF,$05 Jump to #R$E234 if it's too far to the left.
  $E1E4,$04 Jump to #R$E234 if it's too far to the right.
  $E1E8,$02,b$01 Keep only bits 2-4.
  $E1EA,$04 Jump to #R$E234 if this is the gap between them.
  $E1EE,$0C Point #REGix at the entry for this person in #R$E2D4.
  $E1FA,$05 Merge the starting row into the column.
  $E1FF,$05 Take the height of the starting row off the number of pixels.
  $E204,$03 Fetch the high byte of the starting position.
  $E207,$02 Stash the starting position and the number of pixels on the stack.
  $E209,$05 Fetch the offset to the person's sprite cells.
  $E20E,$06 Fetch the position of their arms.
  $E214,$06 Point #REGix at the person.
  $E21A,$06 Jump to #R$E22E if their arms are already raised.
  $E220,$03 The graphic for the right arm is #N($0008,$04,$04) bytes after the
. left one.
  $E223,$03 Use the graphic for their arms being raised: #R$E466.
  $E226,$03 Call #R$E23A.
  $E229,$05 Write #N$0A to *#R$723B.
N $E22E Drop the rubbish from the chosen column.
@ $E22E label=Kanyu_LaunchRubbish
  $E22E,$02 Restore the number of pixels and the starting position from the
. stack.
  $E230,$03 Call #R$98F2.
  $E233,$01 Return.
N $E234 Try again on the next frame.
@ $E234 label=Kanyu_FallingRubbish_Retry
  $E234,$05 Write #N$01 as the delay.
  $E239,$01 Return.
N $E23A Change the graphics for a person's arms. #REGix points to the person,
. and #REGde holds the position of their arms. #REGhl points to the graphic for
. the left arm, and #REGbc holds the distance from there to the one for the
. right arm.
@ $E23A label=Kanyu_DrawArms
  $E23A,$07 Switch the "arms raised" marker, which is an unused byte in the
. first sprite cell.
  $E241,$06 Write the graphic address for the left arm.
  $E247,$01 Move to the graphic for the right arm.
  $E248,$06 Write the graphic address for the right arm.
  $E24E,$01 Stash the position on the stack.
  $E24F,$01 Move the position to #REGhl.
  $E250,$03 Call #R$9914.
  $E253,$01 Restore the position from the stack.
  $E254,$02 Move one cell to the right.
  $E256,$03 Jump to #R$9914.

c $E259 Handler: Kanyu Character
@ $E259 label=Handler_Kanyu_Character
D $E259 Moves the one character in Kanyu who follows Trashman. They stop and
. start at random.
  $E259,$06 Return if *#R$7207 is not equal to #N$03.
  $E25F,$04 Point #REGix at the character (#R$74E0(#N$74E0)).
  $E263,$05 Decrease the state by one and jump to #R$E27A if it is not zero.
  $E268,$03 Call #R$9619.
  $E26B,$04 Point #REGix at the character (#R$74E0(#N$74E0)).
  $E26F,$03 Write the random number: bit 7 chooses if they are moving.
  $E272,$02,b$01 Keep only bits 0-3.
  $E274,$04 Add one, and write how long this lasts for as the state.
  $E278,$02 Jump to #R$E27F.
N $E27A Are they moving?
@ $E27A label=Kanyu_Character_CheckMoving
  $E27A,$05 Return if not.
N $E27F They are moving, so get ready to take a step.
@ $E27F label=Kanyu_Character_Move
  $E27F,$03 Point #REGhl at the character (#R$74E0(#N$74E0)).
  $E282,$03 Call #R$9439.
  $E285,$04 Point #REGix at the character (#R$74E0(#N$74E0)).
  $E289,$06 Jump to #R$E296 if they aren't in the middle of a step.
  $E28F,$04 Finish the step.
  $E293,$03 Jump to #R$9926.
N $E296 Go towards Trashman, in whichever direction is furthest.
@ $E296 label=Kanyu_Character_Follow
  $E296,$03 Call #R$97D7.
  $E299,$02 Compare the vertical distance with the horizontal distance.
  $E29B,$03 Fetch the frame.
  $E29E,$02 Jump to #R$E2AA if the vertical distance isn't the lowest.
  $E2A0,$04 Call #R$E2B4 if they are already facing this way.
  $E2A4,$03 Turn to face the horizontal direction.
  $E2A7,$03 Jump to #R$9926.
N $E2AA Go up or down.
@ $E2AA label=Kanyu_Character_FollowVertical
  $E2AA,$04 Call #R$E2B4 if they are already facing this way.
  $E2AE,$03 Turn to face the vertical direction.
  $E2B1,$03 Jump to #R$9926.
N $E2B4 Take a step forward, if there is nothing in the way. #REGa holds the
. direction.
@ $E2B4 label=Kanyu_Character_Step
  $E2B4,$01 Stash the directions on the stack.
  $E2B5,$03 Fetch the position of the character.
  $E2B8,$03 Call #R$9378.
  $E2BB,$01 Restore the directions from the stack.
  $E2BC,$02,b$01 Keep only bits 0 and 5-6.
  $E2BE,$02 Jump to #R$E2C9 if nothing is in the way.
  $E2C0,$02,b$01 Keep only bit 6.
  $E2C2,$01 Return if it isn't Trashman.
  $E2C3,$05 Set bit 4 ("bumped into a character") of *#R$7200.
  $E2C8,$01 Return.
N $E2C9 Nothing is in the way.
@ $E2C9 label=Kanyu_Character_Step_Clear
  $E2C9,$03 Write the new position.
  $E2CC,$04 Set the "taking a step" bit in the frame.
  $E2D0,$01 Discard the return address.
  $E2D1,$03 Jump to #R$9926.

b $E2D4 Kanyu Throwers
@ $E2D4 label=Kanyu_Throwers
D $E2D4 One entry for each group of columns that rubbish can land in; the fourth
. isn't used. See #R$E194.
W $E2D4,$02 Starting position (without the column).
  $E2D6,$01 The height of the starting position (in pixels).
  $E2D7,$01 Offset to the sprite cells of the person.
W $E2D8,$02 Position of their arms.
L $E2D4,$06,$05

c $E2F2 Animate Pounding
@ $E2F2 label=Animate_Pounding
D $E2F2 Animates the two people who are pounding at the bottom left, by changing
. the middle column of their sprite.
  $E2F2,$05 Decrease *#R$723A by one, and return if it is not zero.
  $E2F7,$02 Write #N$19 to *#R$723A.
  $E2F9,$03 Use the graphics for the first frame: #R$E41E.
  $E2FC,$03 Fetch the current frame from *#R$7239.
  $E2FF,$02,b$01 Flip bit 0, to use the other frame.
  $E301,$03 Write #REGa to *#R$7239.
  $E304,$02 Jump to #R$E309 if it's time for the first frame.
  $E306,$03 Use the graphics for the second frame: #R$E3EE.
N $E309 #REGhl now points to the graphics for this frame.
@ $E309 label=Animate_Pounding_Draw
  $E309,$02 Set a counter in #REGb for three cells.
  $E30B,$03 Both the graphics and the sprite cells are #N$08 bytes long.
  $E30E,$04 Point #REGix at the middle column of the sprite.
N $E312 Change one cell at a time.
@ $E312 label=Animate_Pounding_Loop
  $E312,$06 Write the graphic address to the sprite cell.
  $E318,$03 Move to the next graphic and the next sprite cell.
  $E31B,$02 Decrease the cell counter by one and loop back to #R$E312 until it
. is zero.
N $E31D Redraw all three cells.
  $E31D,$03 Point #REGhl at the position of the top cell.
  $E320,$03 Call #R$9914.
  $E323,$03 Point #REGhl at the position of the middle cell.
  $E326,$03 Call #R$9914.
  $E329,$03 Point #REGhl at the position of the bottom cell.
  $E32C,$03 Jump to #R$9914.

b $E32F Kanyu Scenery
@ $E32F label=Kanyu_Scenery
D $E32F The scenery sprites, drawn by #R$9226.
W $E32F,$04,$02 Sprite definition and position.
  $E333,$01 #COLOUR(#PEEK(#PC)).
L $E32F,$05,$14

b $E393 Kanyu Scenery Sprites
@ $E393 label=Kanyu_ScenerySprites
D $E393 The sprite definitions for the scenery at #R$E32F. The tiles are at
. #R$E3D6, #R$E51D and #R$E58D.
W $E393,$02 Graphics address.
  $E395,$02 Width and height.
W $E397,$04,$02 Flags and priority address, and the offset.
L $E393,$08,$06

b $E3C3 Kanyu Scenery Flags And Priorities
@ $E3C3 label=Kanyu_SceneryFlagsAndPriorities
D $E3C3 Used by the sprite definitions at #R$E393.
  $E3C3,$13

b $E3D6 Graphics: Kanyu Scenery Tiles
@ $E3D6 label=Graphics_Kanyu_SceneryTiles
D $E3D6 Some of the tiles are at #R$E58D instead.
N $E3D6 #UDGTABLE(default,centre,centre,centre,centre,centre,centre)
. { #UDGARRAY$01,$38($E55D-$E565-$08)(kanyu-1)
. | #UDGARRAY$01,$38($E5C5-$E5CD-$08)(kanyu-2)
. | #UDGARRAY$04,$38($E585-$E5B5-$10;$E58D-$E5BD-$10)(kanyu-3)
. | #UDGARRAY$01,$38($E585)(kanyu-4)
. | #UDGARRAY$03,$38($E3D6-$E406-$18;$E3DE-$E40E-$18;$E3E6-$E416-$18)(kanyu-5)
. | #UDGARRAY$02,$38($E436;$E44E;$E43E;$E456;$E446;$E45E)(kanyu-6) }
. UDGTABLE#
  $E3D6,$08 #UDG(#PC)
L $E3D6,$08,$14,$02

t $E476 Messaging: Kanyu Greeting
@ $E476 label=Messaging_Kanyu_Greeting
D $E476 Displayed for a short while in the Kanyu sub-game, by #R$9634.
  $E476,$19,$18:$01 #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(greeting-kanyu)

b $E48F Graphics: Kanyu Rubbish
@ $E48F label=Graphics_Kanyu_Rubbish
D $E48F The rubbish for the Kanyu sub-game.
W $E48F,$02 Graphics address.
  $E491,$02 Width and height.
W $E493,$04,$02 Flags and priority address, and the offset.
  $E497,$01 Flags and priority.
N $E498 The version for falling rubbish is two cells tall, so that it can be
. scrolled down.
W $E498,$02 Graphics address.
  $E49A,$02 Width and height.
W $E49C,$04,$02 Flags and priority address, and the offset.
  $E4A0,$02 Flags and priorities.
  $E4A2,$08 #UDG(#PC)
  $E4AA,$08 #UDGARRAY$01,$38($E4AA)(rubbish-kanyu)
  $E4B2,$08 #UDG(#PC)

b $E4BA Kanyu Collision Map
@ $E4BA label=Kanyu_CollisionMap
D $E4BA Unpacked by #R$9194.
  $E4BA,$62,$08
  $E51C,$01 Terminator.

b $E51D Graphics: Kanyu Tiles
@ $E51D label=Graphics_Kanyu_Tiles
D $E51D The tiles which the map at #R$E5D5 is made from. The scenery uses some
. of them too.
  $E51D,$08 #UDG(#PC)
L $E51D,$08,$0E

b $E58D Graphics: More Kanyu Scenery Tiles
@ $E58D label=Graphics_Kanyu_MoreSceneryTiles
D $E58D The rest of the tiles for the scenery in Kanyu. The finished pictures
. are at #R$E3D6.
  $E58D,$08 #UDG(#PC)
L $E58D,$08,$09

b $E5D5 Kanyu Tile Map
@ $E5D5 label=Kanyu_TileMap
D $E5D5 Unpacked by #R$90A2.
  $E5D5,$9F,$08
  $E674,$01 Terminator.

b $E675 Kanyu Palette
@ $E675 label=Kanyu_Palette
D $E675 The attributes used by #R$E67C.
  $E675,$01 #COLOUR(#PEEK(#PC)).
L $E675,$01,$07

b $E67C Kanyu Attribute Map
@ $E67C label=Kanyu_AttributeMap
D $E67C Unpacked by #R$90FC.
  $E67C,$99,$08
  $E715,$01 Terminator.

b $E716 Sub-Game Data: Sao Paulo
@ $E716 label=SaoPaulo_Data
D $E716 The settings for the Sao Paulo sub-game. Copied by #R$908B.
N $E716 #PUSHS #UDGTABLE { #LOCATION($8FD0)(sao-paulo) } UDGTABLE# #POPS
W $E716,$02 Tile map: #R$E91A.
W $E718,$02 Tile graphics: #R$E8C2.
W $E71A,$02 Attribute map: #R$E9CB.
W $E71C,$02 Palette: #R$E9C7.
  $E71E,$01 Header and footer attribute: #COLOUR(#PEEK(#PC)).
W $E71F,$02 Collision map: #R$EA44.
W $E721,$02 Rubbish sprite.
@ $E723 label=SaoPaulo_SubGame
W $E723,$02 Location subgame routine.
@ $E725 label=SaoPaulo_SetUp
W $E725,$02 Initialisation routine.
W $E727,$02 Trashman's starting position.
W $E729,$02 Message for bumping into someone.
  $E72B,$02 Running costs (in BCD).
  $E72D,$02 Cash earned for each piece of rubbish (in BCD).
  $E72F,$03 Points earned for each piece of rubbish (in BCD).
  $E732,$02 Fine for bumping into someone (in BCD).
  $E734,$01 Number of pieces of rubbish.
W $E735,$02 First character.
W $E737,$02 Character sprites.
W $E739,$02 Falling rubbish (not used).
W $E73B,$02 Falling rubbish sprites (not used).
W $E73D,$02 First position where falling rubbish can land (not used).
  $E73F,$01 Mask for the random delay between falling rubbish.
  $E740,$01 Attribute for Trashman.
  $E741,$01 Number of frames between moves for Trashman.

t $E742 Messaging: Sao Paulo Greeting
@ $E742 label=Messaging_SaoPaulo_Greeting
D $E742 Displayed for a short while in the Sao Paulo sub-game, by #R$9634.
  $E742,$13,$12:$01
. #FONT#($F840,attr=$4E,chars=$00(#STR(#PC)))(greeting-sao-paulo)

c $E755 Initialise: Sao Paulo
@ $E755 label=Initialise_SaoPaulo
D $E755 Sets up the Sao Paulo sub-game.
N $E755 Stop the characters from using some of the cells which Trashman can use.
  $E755,$04 Point #REGix at the list of cells: #R$E8A4.
  $E759,$02 Set a counter in #REGb for #N$07 pairs of cells.
  $E75B,$03 Each cell is #N($0006,$04,$04) bytes long.
N $E75E Stop the characters from using these cells.
@ $E75E label=Initialise_SaoPaulo_Cells
  $E75E,$06 Fetch the address of the first cell in the pair.
  $E764,$02 Make it solid to the characters.
  $E766,$03 Make the next cell solid to the characters too.
  $E769,$04 Move to the next pair.
  $E76D,$02 Decrease the counter by one and loop back to #R$E75E until it is
. zero.
N $E76F Make the row above the playarea (the right-hand half) and the rightmost
. column (except for its last two rows) solid to everyone.
  $E76F,$03 Point #REGhl at the cell before the first one.
  $E772,$03 Set #REGde to #N($0006,$04,$04), to move right by one cell.
  $E775,$03 Call #R$E7BB.
  $E778,$03 Set #REGde to #N($00C0,$04,$04), to move down by one row.
  $E77B,$03 Call #R$E7BB.
N $E77E Draw the #N$08 characters.
  $E77E,$03 Point #REGhl at the starting positions: #R$E8B2.
  $E781,$02 Set a counter in #REGb for #N$08 characters.
  $E783,$04 Point #REGix at the first character: #R$7240.
N $E787 Put each of the characters at their starting position.
@ $E787 label=Initialise_SaoPaulo_Character
  $E787,$01 Stash the character counter on the stack.
  $E788,$0A Write the starting position to the character.
  $E792,$04 Write the frame: facing down.
  $E796,$01 Stash the position pointer on the stack.
  $E797,$04 Write the character pointer to *#R$99E3.
  $E79B,$09 Point *#R$99B8 at the sprite cells of the character.
  $E7A4,$03 Call #R$9929.
  $E7A7,$09 Move to the next character.
  $E7B0,$01 Restore the position pointer from the stack.
  $E7B1,$01 Restore the character counter from the stack.
  $E7B2,$02 Decrease the character counter by one and loop back to #R$E787 until
. it is zero.
  $E7B4,$06 Write #R$7240 to *#R$99E3.
  $E7BA,$01 Return.
N $E7BB Make a run of #N$10 cells solid to everyone. #REGhl points to the cell
. before the first one, and #REGde holds the distance from each cell to the
. next.
@ $E7BB label=SaoPaulo_FillCells
  $E7BB,$02 Set a counter in #REGb for #N$10 cells.
N $E7BD Set the flags of one cell at a time.
@ $E7BD label=SaoPaulo_FillCells_Loop
  $E7BD,$01 Move to the next cell.
  $E7BE,$02 Write the flags.
  $E7C0,$02 Decrease the cell counter by one and loop back to #R$E7BD until it
. is zero.
  $E7C2,$01 Return.

c $E7C3 Handler: Sao Paulo
@ $E7C3 label=Handler_SaoPaulo
D $E7C3 The characters both drop rubbish and pick it up.
N $E7C3 Make a noise for #N$08 frames in every #N$10.
  $E7C3,$03 Fetch the frame count from *#R$EFFC.
  $E7C6,$02,b$01 Keep only bit 3.
  $E7C8,$02 Jump to #R$E7CF during the #N$08 silent frames.
N $E7CA #HTML(#AUDIO0(sao-paulo.wav)(#INCLUDE(SaoPaulo)))
  $E7CA,$05 Set bit 2 ("rubbish dropped" noise) of *#R$EFFF.
N $E7CF Move to the next character, going back to the start after the last one.
@ $E7CF label=SaoPaulo_Character_Next
  $E7CF,$07 Point #REGhl at the character #N($0038,$04,$04) bytes after
. *#R$99E3.
  $E7D6,$05 Jump to #R$E7DE if this isn't past the last character.
  $E7DB,$03 Go back to the first character: #R$7240.
N $E7DE Make this the active character, then see what it's doing.
@ $E7DE label=SaoPaulo_Character_Move
  $E7DE,$03 Write #REGhl to *#R$99E3.
  $E7E1,$03 Call #R$9439.
  $E7E4,$04 Point #REGix at the active character, using *#R$99E3.
  $E7E8,$06 Jump to #R$E7F5 if they aren't in the middle of a step.
  $E7EE,$04 Finish the step.
  $E7F2,$03 Jump to #R$9926.
N $E7F5 The delay byte holds a direction to try first, if there is one.
@ $E7F5 label=SaoPaulo_Character_Step
  $E7F5,$04 Fetch the direction, and keep a copy in #REGe.
  $E7F9,$04 Jump to #R$E806 if there isn't one.
  $E7FD,$03 Call #R$E88E.
  $E800,$04 Clear the direction.
  $E804,$02 Jump to #R$E842 if nothing was in the way.
N $E806 Keep going in the same direction.
@ $E806 label=SaoPaulo_Character_Continue
  $E806,$04 Fetch the frame, and keep a copy in #REGe.
  $E80A,$03 Call #R$E88E.
  $E80D,$02 Jump to #R$E842 if nothing is in the way.
  $E80F,$04 Jump to #R$E819 if it isn't Trashman.
  $E813,$05 Set bit 4 ("bumped into a character") of *#R$7200.
  $E818,$01 Return.
N $E819 Go around another character, or turn back from the scenery.
@ $E819 label=SaoPaulo_Character_Blocked
  $E819,$02 Test if this is another character.
  $E81B,$04 Fetch the frame, and keep a copy in #REGd.
  $E81F,$02 Jump to #R$E823 if it's another character, to try the same direction
. again.
  $E821,$02,b$01 Use the opposite direction.
N $E823 The new direction is remembered in case it's needed later.
@ $E823 label=SaoPaulo_Character_Turn
  $E823,$03 Write the direction to try after the next step.
  $E826,$03 Call #R$9619.
  $E829,$04 Point #REGix at the active character, using *#R$99E3.
  $E82D,$02,b$01 Keep only bit 4.
  $E82F,$02,b$01 Set bit 3, so the direction always changes by a quarter turn.
  $E831,$04 Flip these bits in the direction, and store it in #REGe.
  $E835,$03 Call #R$E88E.
  $E838,$02 Jump to #R$E842 if nothing is in the way.
  $E83A,$01 Fetch the direction.
  $E83B,$02,b$01 Use the opposite direction.
  $E83D,$01 Store it in #REGe.
  $E83E,$03 Call #R$E88E.
  $E841,$01 Return if something is in the way.
N $E842 Take the step.
@ $E842 label=SaoPaulo_Character_TakeStep
  $E842,$06 Write the new position.
  $E848,$05 Write the frame, with the "taking a step" bit set.
  $E84D,$04 Jump to #R$E876 if there isn't any rubbish here.
N $E851 The character picks up the rubbish. The player isn't paid for this, so
. make sure that the "rubbish collected" bit isn't left set (unless it was set
. already).
  $E851,$03 Fetch Trashman's state from *#R$7200.
  $E854,$02,b$01 Keep only bit 0.
  $E856,$01 Stash the result on the stack.
  $E857,$03 Call #R$939D.
  $E85A,$06 Decrease *#R$99AD by one and jump to #R$E86C if it is now zero.
  $E860,$01 Restore the result from the stack.
  $E861,$03 Jump to #R$9926 if the bit was already set.
  $E864,$05 Reset bit 0 of *#R$7200.
  $E869,$03 Jump to #R$9926.
N $E86C There is no rubbish left, so this location is complete.
@ $E86C label=SaoPaulo_Complete
  $E86C,$05 Set bit 0 ("Location Cleaned Up") of *#R$EFFA.
  $E871,$04 Restore the stack pointer from *#R$99AE, to leave the sub-game.
  $E875,$01 Return.
N $E876 Drop some rubbish for one step in every #N$20.
@ $E876 label=SaoPaulo_Character_DropRubbish
  $E876,$03 Call #R$9619.
  $E879,$02,b$01 Keep only bits 0-2, 4 and 6.
  $E87B,$03 Jump to #R$9926 if they aren't dropping any rubbish this time.
  $E87E,$05 Set the attribute to #INK($07), using *#R$99AA.
  $E883,$03 Call #R$994D.
  $E886,$05 Set the attribute to #INK($00), using *#R$99AA.
  $E88B,$03 Jump to #R$9926.
N $E88E Test if something is in the way. #REGa holds the direction to test. This
. returns the neighbouring position in #REGhl and the flags for that cell in
. #REGd, with the zero flag set if nothing is in the way.
@ $E88E label=SaoPaulo_CheckDirection
  $E88E,$06 Fetch the position.
  $E894,$03 Call #R$9378.
  $E897,$01 Store the flags in #REGd.
  $E898,$02,b$01 Keep only bits 1 and 5-6.
  $E89A,$01 Return.

b $E89B Sao Paulo Rubbish Sprite
@ $E89B label=SaoPaulo_RubbishSprite
D $E89B The sprite definition for the rubbish in Sao Paulo. The tile is one of
. those at #R$E8C2, and it's blank.
N $E89B #UDGARRAY$01,$38($E902)(rubbish-sao-paulo)
W $E89B,$02 Graphics address.
  $E89D,$02 Width and height.
W $E89F,$04,$02 Flags and priority address, and the offset.
  $E8A3,$01 Flags and priority.

b $E8A4 Sao Paulo Cells And Positions
@ $E8A4 label=SaoPaulo_Cells
D $E8A4 The setup data for #R$E755.
N $E8A4 The first of each pair of cells which the characters can't use.
W $E8A4,$0E,$02
N $E8B2 The starting positions of the characters.
W $E8B2,$10,$02

b $E8C2 Graphics: Sao Paulo Tiles
@ $E8C2 label=Graphics_SaoPaulo_Tiles
D $E8C2 The tiles which the map at #R$E91A is made from.
  $E8C2,$08 #UDG(#PC)
L $E8C2,$08,$0B

b $E91A Sao Paulo Tile Map
@ $E91A label=SaoPaulo_TileMap
D $E91A Unpacked by #R$90A2.
  $E91A,$AC,$08
  $E9C6,$01 Terminator.

b $E9C7 Sao Paulo Palette
@ $E9C7 label=SaoPaulo_Palette
D $E9C7 The attributes used by #R$E9CB.
  $E9C7,$01 #COLOUR(#PEEK(#PC)).
L $E9C7,$01,$04

b $E9CB Sao Paulo Attribute Map
@ $E9CB label=SaoPaulo_AttributeMap
D $E9CB Unpacked by #R$90FC.
  $E9CB,$78,$08
  $EA43,$01 Terminator.

b $EA44 Sao Paulo Collision Map
@ $EA44 label=SaoPaulo_CollisionMap
D $EA44 Unpacked by #R$9194.
  $EA44,$4F,$08
  $EA93,$01 Terminator.

b $EA94 Graphics: Sao Paulo Characters
@ $EA94 label=Graphics_SaoPaulo_Characters
D $EA94 The sprite definitions for the characters in Sao Paulo, followed by the
. tiles which they use.
N $EA94 The assembled sprites.
. #UDGTABLE(default,centre,centre,centre,centre)
. { =h Right | =h Down | =h Left | =h Up }
. { #UDGARRAY$02,$38($EAE2;$EAFA;$EAEA;$EB02;$EAF2;$EB0A)(sao-1)
. | #UDGARRAY$01,$38($EB42-$EB52-$08)(sao-paulo-character-2)
. | #UDGARRAY$02,$38($EB7A;$EB92;$EB82;$EB9A;$EB8A;$EBA2)(sao-3)
. | #UDGARRAY$01,$38($EBDA-$EBF2-$08)(sao-paulo-character-4) }
. { #UDGARRAY$02,$38($EB12;$EB2A;$EB1A;$EB32;$EB22;$EB3A)(sao-5)
. | #UDGARRAY$01,$38($EB5A-$EB72-$08)(sao-paulo-character-6)
. | #UDGARRAY$02,$38($EBAA;$EBC2;$EBB2;$EBCA;$EBBA;$EBD2)(sao-7)
. | #UDGARRAY$01,$38($EBFA-$EC12-$08)(sao-paulo-character-8) }
. UDGTABLE#
W $EA94,$02 Graphics address.
  $EA96,$02 Width and height.
W $EA98,$04,$02 Flags and priority address, and the offset.
L $EA94,$08,$08,$02
N $EAD4 Flags and priorities.
  $EAD4,$0E
N $EAE2 Tiles.
  $EAE2,$08 #UDG(#PC)
L $EAE2,$08,$27,$02

u $EC1A
  $EC1A,$03C3

g $EFDD Sound: Note End
@ $EFDD label=Sound_NoteEnd
D $EFDD The frame count at which the current note finishes. Used by the routine
. at #R$8079.
B $EFDD,$01

g $EFDE Sound: Tune Pointer
@ $EFDE label=Sound_TunePointer
D $EFDE Points to the next note in #R$8FEB. Used by the routine at #R$8079.
W $EFDE,$02

g $EFE0 Active Key Map
@ $EFE0 label=Active_KeyMap
D $EFE0 Used by the routines at #R$83AA and #R$85E7.
N $EFE0 Right.
N $EFE3 Down.
N $EFE6 Left.
N $EFE9 Up.
N $EFEC Fire.
W $EFE0,$02 Port.
B $EFE2,$01 The bit for this control.
L $EFE0,$03,$05,$02

u $EFEF
B $EFEF,$03

g $EFF2 Pointer: Active Player
@ $EFF2 label=Pointer_ActivePlayer
D $EFF2 Points to either #R$8C28 or #R$8C38.
W $EFF2,$02

g $EFF4 Active Player Score
@ $EFF4 label=ActivePlayer_Score
D $EFF4 Held in BCD, with the lowest digits first. Used by the routines at
. #R$883C and #R$9634.
B $EFF4,$03,$01

g $EFF7 Active Player Cash
@ $EFF7 label=ActivePlayer_Cash
D $EFF7 Held in BCD, with the lowest digits first. Used by the routines at
. #R$883C and #R$9634.
N $EFF7 See #POKE(9999,£9999).
B $EFF7,$01
@ $EFF8 label=ActivePlayer_Cash_HighDigits
B $EFF8,$01

g $EFF9 Active Player Cash Padding
@ $EFF9 label=ActivePlayer_Cash_Padding
D $EFF9 Always zero. The profit at #R$EFF7 is only two bytes long, but three are
. added to the score, so this is the last one. Used by the routine at #R$883C.
B $EFF9,$01

g $EFFA Game State: Events
@ $EFFA label=GameState_Events
D $EFFA #TABLE(default,centre,centre)
. { =h Bit | =h Meaning }
. { #N$00 | Location Cleaned Up }
. { #N$01 | Has Bonus Points? }
. { #N$02 | Deported From Russia }
. { #N$03 | Hit By The Bull }
. { #N$04 | Stranded }
. { #N$05 | Can't Afford To Fly }
. { #N$06 | Completed All Locations }
. { #N$07 | Flying To New Destination }
. TABLE#
B $EFFA,$01

g $EFFB Game State: Flags
@ $EFFB label=GameState_Flags
D $EFFB #TABLE(default,centre,centre)
. { =h Bit | =h Meaning }
. { #N$00 | Ticker On/ Off }
. { #N$01 | Flight Path In-Progress/ Complete }
. { #N$02 | Unused }
. { #N$03 | Unused }
. { #N$04 | Used for printing scores/ stripping off leading zeroes }
. { #N$05 | 1UP/ 2UP Game }
. { #N$06 | High Scores Shown }
. { #N$07 | Unused }
. TABLE#
B $EFFB,$01

g $EFFC Current Frame
@ $EFFC label=CurrentFrame
D $EFFC A copy of the lowest byte of #SKOOLKID$5C78(FRAMES), taken by #R$8079.
B $EFFC,$01

g $EFFD Sound: Delay Counter
@ $EFFD label=Sound_DelayCounter
D $EFFD Counts down until the speaker is toggled. Used by the routine at
. #R$8079.
B $EFFD,$01

g $EFFE Sound: Pitch
@ $EFFE label=Sound_Pitch
D $EFFE The delay between each toggle of the speaker. Used by the routine at
. #R$8079.
B $EFFE,$01

g $EFFF Sound: Requests
@ $EFFF label=Sound_Requests
D $EFFF Set one of these bits to make a sound. If more than one is set, the
. first in this table is played.
. #TABLE(default,centre,centre)
. { =h Bit | =h Meaning }
. { #N$01 | The tune is playing }
. { #N$00 | Start the tune }
. { #N$02 | Rubbish dropped }
. { #N$03 | Rubbish collected }
. { #N$04 | Tone (lowest pitch) }
. { #N$05 | Tone }
. { #N$06 | Tone }
. { #N$07 | Tone (highest pitch) }
. TABLE#
B $EFFF,$01

b $F000 World Map Data
@ $F000 label=WorldMap_Data
D $F000 The world map, stored as the lengths of alternate runs of clear and set
. pixels. It is unpacked by #R$8146.
  $F000,$0840,$10

b $F840 Font
@ $F840 label=Font
D $F840 The game's own font, in ASCII order starting with the space.
  $F840,$08 #UDG(#PC,attr=$38)
L $F840,$08,$5B

u $FB18
  $FB18,$0400

u $FF18
D $FF18 What's left of the stack which was in use until #R$8003 moves it.
B $FF18,$40,$08

u $FF58
D $FF58 The letters "A" to "U", which the ROM copies here when the computer
. starts. The game doesn't use them.
B $FF58,$08 #UDG(#PC)
L $FF58,$08,$15
