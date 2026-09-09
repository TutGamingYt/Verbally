# -*- coding: utf-8 -*-
"""Genera supabase/seed_verbs.sql y lib/data/seed/seed_verbs_full.dart
con ~200 verbos repartidos en niveles de 3 verbos NUEVOS cada uno.

Cada nivel enseña exactamente 3 verbos distintos. El dificultad de cada
verbo pasa a ser el número de nivel en el que se introduce (1..N)."""

# Cada verbo: (base, past, participle, spanish, pronunciation, tip, ex_present, ex_past, ex_participle)
# 10 niveles x 20 verbos = 200 verbos DISTINTOS.

LEVELS = {
1: [
("Go","Went","Gone","ir","gou / went / gon","GO=ir, WENT=fui, GONE=ido","I go to school.","I went to school yesterday.","I have gone to school."),
("Eat","Ate","Eaten","comer","iit / eit / iitn","EAT=comer, ATE=comí, EATEN=comido","I eat breakfast.","I ate breakfast.","I have eaten."),
("See","Saw","Seen","ver","sii / soo / siin","SEE=ver, SAW=vi, SEEN=visto","I see you.","I saw you.","I have seen you."),
("Come","Came","Come","venir","kam / keim / kam","COME=venir, CAME=vino, COME igual","Come here.","She came home.","I have come."),
("Have","Had","Had","tener","jav / jad / jad","HAVE y HAD, cambia una letra","I have a car.","I had a car.","I have had."),
("Make","Made","Made","hacer","meik / meid / meid","MAKE=hacer, MADE=hecho","I make coffee.","I made coffee.","I have made."),
("Take","Took","Taken","tomar/llevar","teik / tuk / teikn","TAKE=tomar, TOOK=tomé, TAKEN=tomado","I take a bus.","I took a bus.","I have taken."),
("Give","Gave","Given","dar","giv / geiv / givn","GIVE=dar, GAVE=di, GIVEN=dado","I give gifts.","I gave a gift.","I have given."),
("Say","Said","Said","decir","sei / sed / sed","SAY=decir, SAID=dijo","I say hello.","I said goodbye.","I have said it."),
("Know","Knew","Known","saber/conocer","nou / niu / noun","KNOW=saber, KNEW=supe, KNOWN=sabido","I know the answer.","I knew it.","I have known."),
("Get","Got","Gotten","obtener","get / got / gotn","GET=obtener, GOT=obtuve, GOTTEN=obtenido","I get up.","I got up.","I have gotten."),
("Think","Thought","Thought","pensar","zink / zoot / zoot","THINK=pensar, THOUGHT=pensé","I think a lot.","I thought about it.","I have thought."),
("Tell","Told","Told","decir/contar","tel / tould / tould","TELL=contar, TOLD=conté","Tell me a story.","I told him.","I have told."),
("Find","Found","Found","encontrar","faind / faund / faund","FIND=encontrar, FOUND=encontré","I find keys.","I found it.","I have found."),
("Leave","Left","Left","dejar/irse","liiv / left / left","LEAVE=dejar, LEFT=dejé","I leave home.","I left early.","I have left."),
("Feel","Felt","Felt","sentir","fiil / felt / felt","FEEL=sentir, FELT=sentí","I feel happy.","I felt happy.","I have felt."),
("Meet","Met","Met","conocer (persona)","miit / met / met","MEET=conocer, MET=conocí","I meet friends.","I met her.","I have met."),
("Sleep","Slept","Slept","dormir","sliip / slept / slept","SLEEP=dormir, SLEPT=dormí","I sleep well.","I slept well.","I have slept."),
("Keep","Kept","Kept","mantener/guardar","kiip / kept / kept","KEEP=guardar, KEPT=guardé","Keep it safe.","I kept it.","I have kept."),
("Bring","Brought","Brought","traer","bring / broot / broot","BRING=traer, BROUGHT=traje","I bring food.","I brought food.","I have brought."),
],
2: [
("Buy","Bought","Bought","comprar","bai / boot / boot","BUY=comprar, BOUGHT=compré","I buy fruit.","I bought fruit.","I have bought."),
("Write","Wrote","Written","escribir","rait / rout / ritn","WRITE=escribir, WROTE=escribí, WRITTEN=escrito","I write letters.","I wrote a letter.","I have written."),
("Read","Read","Read","leer","riid / red / red","READ igual, cambia la pronunciación","I read books.","I read a book.","I have read."),
("Drink","Drank","Drunk","beber","drink / drank / drank","DRINK=beber, DRANK=bebí, DRUNK=bebido","I drink water.","I drank water.","I have drunk."),
("Run","Ran","Run","correr","ran / ran / ran","RUN=correr, RAN=corrí, RUN igual","I run fast.","I ran fast.","I have run."),
("Speak","Spoke","Spoken","hablar","spiik / spouk / spoukn","SPEAK=hablar, SPOKE=hablé, SPOKEN=hablado","I speak Spanish.","I spoke to her.","I have spoken."),
("Swim","Swam","Swum","nadar","suim / suam / suam","SWIM=nadar, SWAM=nadé, SWUM=nadado","I swim daily.","I swam yesterday.","I have swum."),
("Sing","Sang","Sung","cantar","sing / sang / sang","SING=cantar, SANG=canté, SUNG=cantado","I sing songs.","I sang a song.","I have sung."),
("Sit","Sat","Sat","sentarse","sit / sat / sat","SIT=sentarse, SAT=me senté","I sit here.","I sat down.","I have sat."),
("Stand","Stood","Stood","estar de pie","stand / stud / stud","STAND=de pie, STOOD=estuve de pie","I stand up.","I stood up.","I have stood."),
("Wake","Woke","Woken","despertar","ueik / wouk / woukn","WAKE=despertar, WOKE=desperté","I wake early.","I woke up.","I have woken."),
("Drive","Drove","Driven","conducir","draiv / drouv / drivn","DRIVE=conducir, DROVE=conduje","I drive a car.","I drove to work.","I have driven."),
("Fly","Flew","Flown","volar","flai / flu / floun","FLY=volar, FLEW=volé, FLOWN=volado","I fly kites.","I flew a kite.","I have flown."),
("Break","Broke","Broken","romper","breik / brouk / broukn","BREAK=romper, BROKE=rompí, BROKEN=roto","I break things.","I broke a glass.","I have broken."),
("Choose","Chose","Chosen","elegir","chuus / chous / chouzn","CHOOSE=elegir, CHOSE=elegí, CHOSEN=elegido","I choose carefully.","I chose red.","I have chosen."),
("Draw","Drew","Drawn","dibujar","droo / dru / droon","DRAW=dibujar, DREW=dibujé, DRAWN=dibujado","I draw pictures.","I drew a flower.","I have drawn."),
("Grow","Grew","Grown","crecer/cultivar","grou / gru / groun","GROW=crecer, GREW=crecí, GROWN=crecido","Plants grow.","I grew up.","I have grown."),
("Hold","Held","Held","sostener","jould / jeld / jeld","HOLD=sostener, HELD=sostuve","I hold it.","I held it.","I have held."),
("Show","Showed","Shown","mostrar","shou / shoud / shoun","SHOW=mostrar, SHOWED=mostré, SHOWN=mostrado","I show photos.","I showed him.","I have shown."),
("Ride","Rode","Ridden","montar/conducir","raid / roud / ridn","RIDE=montar, RODE=monté, RIDDEN=montado","I ride a bike.","I rode a horse.","I have ridden."),
],
3: [
("Begin","Began","Begun","empezar","bigin / bigan / bigan","BEGIN=empezar, BEGAN=empecé","I begin work.","I began today.","I have begun."),
("Become","Became","Become","convertirse","bikam / bikeim / bikam","BECOME=llegar a ser, BECAME=me volví","I become strong.","I became a doctor.","I have become."),
("Fall","Fell","Fallen","caer","fool / fel / follen","FALL=caer, FELL=caí, FALLEN=caído","Leaves fall.","I fell down.","I have fallen."),
("Send","Sent","Sent","enviar","send / sent / sent","SEND=enviar, SENT=envié","I send emails.","I sent a message.","I have sent."),
("Spend","Spent","Spent","gastar/pasar","spend / spent / spent","SPEND=gastar, SPENT=gasté","I spend money.","I spent too much.","I have spent."),
("Build","Built","Built","construir","bild / bilt / bilt","BUILD=construir, BUILT=construí","I build houses.","I built a house.","I have built."),
("Pay","Paid","Paid","pagar","pei / peid / peid","PAY=pagar, PAID=pagué","I pay cash.","I paid the bill.","I have paid."),
("Lose","Lost","Lost","perder","luus / lost / lost","LOSE=perder, LOST=perdí","I lose my keys.","I lost my phone.","I have lost."),
("Win","Won","Won","ganar","uin / wan / wan","WIN=ganar, WON=gané","I win games.","I won the match.","I have won."),
("Teach","Taught","Taught","enseñar","tiich / toot / toot","TEACH=enseñar, TAUGHT=enseñé","I teach math.","I taught English.","I have taught."),
("Throw","Threw","Thrown","lanzar","zrou / zru / zroun","THROW=lanzar, THREW=lancé","I throw the ball.","I threw it.","I have thrown."),
("Wear","Wore","Worn","usar (ropa)","uer / wour / wuorn","WEAR=llevar puesto, WORE=llevé","I wear a coat.","I wore a jacket.","I have worn."),
("Steal","Stole","Stolen","robar","stiil / stoul / stouln","STEAL=robar, STOLE=robé, STOLEN=robado","I never steal.","He stole it.","It was stolen."),
("Catch","Caught","Caught","atrapar","kach / koot / koot","CATCH=atrapar, CAUGHT=atrapé","I catch the ball.","I caught it.","I have caught."),
("Fight","Fought","Fought","luchar","fait / foot / foot","FIGHT=luchar, FOUGHT=luché","I fight for it.","I fought hard.","I have fought."),
("Shoot","Shot","Shot","disparar","shuut / shot / shot","SHOOT=disparar, SHOT=disparé","I shoot the ball.","I shot a goal.","I have shot."),
("Rise","Rose","Risen","elevarse","raiz / rous / rizn","RISE=elevarse, ROSE=elevó","The sun rises.","The sun rose.","The sun has risen."),
("Shine","Shone","Shone","brillar","shain / shoun / shoun","SHINE=brillar, SHONE=brilló","Stars shine.","The sun shone.","It has shone."),
("Freeze","Froze","Frozen","congelar","friis / frous / frouzn","FREEZE=congelar, FROZE=congelé","Water freezes.","It froze.","It has frozen."),
("Hide","Hid","Hidden","esconder","jaid / jid / jidn","HIDE=esconder, HID=escondí, HIDDEN=escondido","I hide toys.","I hid it.","It is hidden."),
],
4: [
("Lay","Laid","Laid","poner/tender","lei / leid / leid","LAY=poner, LAID=puse","I lay the table.","I laid it down.","I have laid."),
("Lie","Lay","Lain","recostarse","lai / lei / lein","LIE=recostarse, LAY=me recosté","I lie down.","I lay down.","I have lain."),
("Shake","Shook","Shaken","agitar","sheik / shuk / sheikn","SHAKE=agitar, SHOOK=agité, SHAKEN=agitado","I shake hands.","I shook his hand.","I have shaken."),
("Forget","Forgot","Forgotten","olvidar","forget / forgot / forgotn","FORGET=olvidar, FORGOT=olvidé, FORGOTTEN=olvidado","I forget names.","I forgot it.","I have forgotten."),
("Forgive","Forgave","Forgiven","perdonar","forgiv / forgeiv / forgivn","FORGIVE=perdonar, FORGAVE=perdoné","I forgive you.","I forgave you.","I have forgiven."),
("Sell","Sold","Sold","vender","sel / sould / sould","SELL=vender, SOLD=vendí","I sell cars.","I sold a car.","I have sold."),
("Smell","Smelt","Smelt","oler","smel / smelt / smelt","SMELL=oler, SMELT=olí","I smell flowers.","I smelt it.","I have smelt."),
("Cost","Cost","Cost","costar","cost / cost / cost","COST igual en las tres","It costs a lot.","It cost less.","It has cost."),
("Cut","Cut","Cut","cortar","kat / kat / kat","CUT igual en las tres","I cut paper.","I cut the cake.","I have cut."),
("Hit","Hit","Hit","golpear","jit / jit / jit","HIT igual en las tres","I hit the ball.","I hit the target.","I have hit."),
("Put","Put","Put","poner","put / put / put","PUT igual en las tres","I put the book down.","I put it there.","I have put it."),
("Set","Set","Set","establecer","set / set / set","SET igual en las tres","I set the table.","I set it up.","I have set it."),
("Feed","Fed","Fed","alimentar","fiid / fed / fed","FEED=alimentar, FED=alimenté","I feed the dog.","I fed the cat.","I have fed."),
("Lead","Led","Led","liderar","liid / led / led","LEAD=liderar, LED=lideré","I lead the team.","I led the way.","I have led."),
("Mean","Meant","Meant","significar","miin / ment / ment","MEAN=significar, MEANT=significó","What does it mean?","It meant a lot.","It has meant."),
("Hear","Heard","Heard","oír","jir / jerd / jerd","HEAR=oír, HEARD=oí","I hear music.","I heard it.","I have heard."),
("Light","Lit","Lit","encender","lait / lit / lit","LIGHT=encender, LIT=encendí","I light candles.","I lit a candle.","I have lit."),
("Let","Let","Let","permitir","let / let / let","LET igual en las tres","Let me help.","I let him go.","I have let it."),
("Hurt","Hurt","Hurt","doler","jert / jert / jert","HURT igual en las tres","I hurt my leg.","I hurt it.","I have hurt."),
("Beat","Beat","Beaten","vencer","biit / biit / biitn","BEAT=vencer, igual en pasado","I beat him.","I beat the record.","I have beaten."),
],
5: [
("Bend","Bent","Bent","doblar","bend / bent / bent","BEND=doblar, BENT=doblé","I bend the wire.","I bent it.","I have bent."),
("Bite","Bit","Bitten","morder","bait / bit / bitn","BITE=morder, BIT=mordí, BITTEN=mordido","I bite into it.","The dog bit me.","It has bitten."),
("Blow","Blew","Blown","soplar","blou / blu / bloun","BLOW=soplar, BLEW=sopré, BLOWN=soplado","I blow balloons.","I blew the candle.","I have blown."),
("Burn","Burnt","Burnt","quemar","bern / bernt / bernt","BURN=quemar, BURNT=quemé","I burn paper.","I burnt it.","I have burnt."),
("Climb","Climbed","Climbed","escalar","klaim / klaimd / klaimd","CLIMB es regular, la b muda","I climb mountains.","I climbed it.","I have climbed."),
("Deal","Dealt","Dealt","tratar","diil / delt / delt","DEAL=tratar, DEALT=traté","I deal with it.","I dealt with it.","I have dealt."),
("Dig","Dug","Dug","cavar","dig / dag / dag","DIG=cavar, DUG=cavé","I dig holes.","I dug a hole.","I have dug."),
("Dream","Dreamt","Dreamt","soñar","driim / dremt / dremt","DREAM=soñar, DREAMT=soñé","I dream at night.","I dreamt of you.","I have dreamt."),
("Hang","Hung","Hung","colgar","jang / jang / jang","HANG=colgar, HUNG=colgué","I hang pictures.","I hung it.","I have hung."),
("Kneel","Knelt","Knelt","arrodillarse","niil / nelt / nelt","KNEEL=arrodillarse, la k muda","I kneel down.","I knelt.","I have knelt."),
("Lend","Lent","Lent","prestar","lend / lent / lent","LEND=prestar, LENT=presté","I lend money.","I lent him money.","I have lent."),
("Rent","Rented","Rented","alquilar","rent / rented / rented","RENT es regular, -ed","I rent a flat.","I rented it.","I have rented."),
("Spin","Spun","Spun","girar","spin / span / span","SPIN=girar, SPUN=giré","I spin the wheel.","I spun it.","I have spun."),
("Split","Split","Split","dividir","split / split / split","SPLIT igual en las tres","I split the bill.","I split it.","I have split."),
("Stick","Stuck","Stuck","pegar/atascar","stik / stak / stak","STICK=pegar, STUCK=pegué","I stick a stamp.","I stuck it.","I have stuck."),
("Strike","Struck","Struck","golpear","straik / strak / strak","STRIKE=golpear, STRUCK=golpeé","I strike the match.","I struck it.","I have struck."),
("Sweep","Swept","Swept","barrer","suiip / suept / suept","SWEEP=barrer, SWEPT=barrió","I sweep the floor.","I swept it.","I have swept."),
("Tear","Tore","Torn","rasgar","tear / toor / tuorn","TEAR=rasgar, TORE=rasgó","I tear paper.","I tore it.","I have torn."),
("Understand","Understood","Understood","entender","anderstand / anderstud","UNDERSTAND=entender, UNDERSTOOD=entendí","I understand you.","I understood.","I have understood."),
("Withdraw","Withdrew","Withdrawn","retirar","uizdroo / uizdru","WITHDRAW=retirar, WITHDREW=retiré","I withdraw money.","I withdrew it.","I have withdrawn."),
],
6: [
("Bet","Bet","Bet","apostar","bet / bet / bet","BET igual en las tres","I bet on it.","I bet 10 dollars.","I have bet."),
("Cast","Cast","Cast","lanzar/repartir","kast / kast / kast","CAST igual en las tres","I cast a line.","I cast it.","I have cast."),
("Flee","Fled","Fled","huir","flii / fled / fled","FLEE=huir, FLED=huyó","I flee danger.","They fled.","They have fled."),
("Grind","Ground","Ground","moler","graind / graund / graund","GRIND=moler, GROUND=molió","I grind coffee.","I ground it.","I have ground."),
("Knit","Knitted","Knitted","tejer","nit / nitid / nitid","KNIT=tejer, la k muda","I knit sweaters.","I knitted it.","I have knitted."),
("Lean","Leant","Leant","inclinarse","liin / lent / lent","LEAN=inclinar, LEANT=incliné","I lean on it.","I leant on it.","I have leant."),
("Leap","Leapt","Leapt","saltar","liip / lept / lept","LEAP=saltar, LEAPT=saltó","I leap high.","I leapt over.","I have leapt."),
("Mislead","Misled","Misled","engañar","misliid / misled / misled","MISLEAD=engañar, MISLED=engañó","Don't mislead me.","He misled us.","He has misled."),
("Mistake","Mistook","Mistaken","confundir","misteik / mistuk","MISTAKE=equivocar, MISTOOK=confundí","I mistake names.","I mistook him.","I have mistaken."),
("Overcome","Overcame","Overcome","superar","ouvrkam / ouvrkeim","OVERCOME=superar, OVERCAME=superé","I overcome fears.","I overcame it.","I have overcome."),
("Quit","Quit","Quit","renunciar","kuit / kuit / kuit","QUIT igual en las tres","I quit my job.","I quit yesterday.","I have quit."),
("Rid","Rid","Rid","librar","rid / rid / rid","RID igual en las tres","Get rid of it.","I rid the house.","I have rid it."),
("Sew","Sewed","Sewn","coser","sou / soud / soun","SEW=coser, SEWN=cosido","I sew clothes.","I sewed it.","I have sewn."),
("Shut","Shut","Shut","cerrar","shut / shut / shut","SHUT igual en las tres","Shut the door.","I shut it.","I have shut."),
("Slide","Slid","Slid","deslizar","slaid / slid / slid","SLIDE=deslizar, SLID=deslizó","I slide down.","I slid down.","I have slid."),
("Sow","Sowed","Sown","sembrar","sou / soud / soun","SOW=sembrar, SOWN=sembrado","I sow seeds.","I sowed them.","I have sown."),
("Spell","Spelt","Spelt","deletrear","spel / spelt / spelt","SPELL=deletrear, SPELT=deletreé","I spell words.","I spelt it.","I have spelt."),
("Spill","Spilt","Spilt","derramar","spil / spilt / spilt","SPILL=derramar, SPILT=derramé","I spill milk.","I spilt it.","I have spilt."),
("Spoil","Spoilt","Spoilt","estropear","spoil / spoilt / spoilt","SPOIL=estropear, SPOILT=estropeó","I spoil it.","I spoilt it.","I have spoilt."),
("Swear","Swore","Sworn","jurar","suer / suour / suuorn","SWEAR=jurar, SWORE=juró","I swear it's true.","I swore.","I have sworn."),
],
7: [
("Sweat","Sweat","Sweat","sudar","suet / suet / suet","SWEAT igual en las tres","I sweat a lot.","I sweated.","I have sweat."),
("Swell","Swelled","Swollen","hinchar","suel / sueld / suouln","SWELL=hinchar, SWOLLEN=hinchado","My knee swells.","It swelled.","It has swollen."),
("Swing","Swung","Swung","balancear","suing / suang / suang","SWING=balancear, SWUNG=balanceó","I swing the bat.","I swung it.","I have swung."),
("Upset","Upset","Upset","molestar","apset / apset / apset","UPSET igual en las tres","Don't upset me.","It upset me.","It has upset me."),
("Weep","Wept","Wept","llorar","uiip / uept / uept","WEEP=llorar, WEPT=lloró","I weep silently.","I wept.","I have wept."),
("Wet","Wet","Wet","mojar","uet / uet / uet","WET igual en las tres","I wet my hair.","I wet it.","I have wet it."),
("Wind","Wound","Wound","dar cuerda","uaind / uaund / uaund","WIND=dar cuerda, WOUND=dio cuerda","I wind the clock.","I wound it.","I have wound it."),
("Wring","Wrung","Wrung","escurrir","ring / rung / rung","WRING=escurrir, la w muda","I wring it.","I wrung it.","I have wrung."),
("Arise","Arose","Arisen","surgir","araiz / arouz / arizn","ARISE=surgir, AROSE=surgió","Problems arise.","It arose.","It has arisen."),
("Awake","Awoke","Awoken","despertar(se)","aueik / auouk / auoukn","AWAKE=despertar, AWOKE=despertó","I awake early.","I awoke.","I have awoken."),
("Bleed","Bled","Bled","sangrar","bliid / bled / bled","BLEED=sangrar, BLED=sangró","I bleed easily.","It bled.","It has bled."),
("Breed","Bred","Bred","criar","briid / bred / bred","BREED=criar, BRED=crió","I breed dogs.","I bred them.","I have bred."),
("Broadcast","Broadcast","Broadcast","transmitir","brordkast / brordkast","BROADCAST igual en las tres","I broadcast live.","I broadcast it.","I have broadcast."),
("Foresee","Foresaw","Foreseen","prever","forsii / forsoo / forsiin","FORESEE=prever, FORESAW=previó","I foresee it.","I foresaw it.","I have foreseen."),
("Ring","Rang","Rung","sonar/timbrar","ring / rang / rang","RING=sonar, RANG=sonó","I ring the bell.","I rang it.","I have rung."),
("Seek","Sought","Sought","buscar","siik / soot / soot","SEEK=buscar, SOUGHT=buscó","I seek truth.","I sought it.","I have sought."),
("Shrink","Shrank","Shrunk","encoger","shrink / shrank / shrunk","SHRINK=encoger, SHRANK=encogió","Clothes shrink.","It shrank.","It has shrunk."),
("Sink","Sank","Sunk","hundir","sink / sank / sank","SINK=hundir, SANK=hundió","Boats sink.","It sank.","It has sunk."),
("Slay","Slew","Slain","matar","slei / slu / slein","SLAY=matar, SLEW=mató","I slay dragons.","I slew it.","I have slain."),
("Speed","Sped","Sped","acelerar","spiid / sped / sped","SPEED=acelerar, SPED=aceleró","I speed up.","I sped up.","I have sped."),
],
8: [
("Bind","Bound","Bound","atar","baind / baund / baund","BIND=atar, BOUND=ató","I bind the rope.","I bound it.","I have bound."),
("Creep","Crept","Crept","arrastrarse","kriip / krept / krept","CREEP=arrastrarse, CREPT=se arrastró","I creep quietly.","I crept.","I have crept."),
("Fling","Flung","Flung","arrojar","fling / flang / flang","FLING=arrojar, FLUNG=arrojó","I fling it.","I flung it.","I have flung."),
("Forsake","Forsook","Forsaken","abandonar","forseik / forsuuk","FORSAKE=abandonar, FORSOOK=abandonó","I forsake it.","I forsook it.","I have forsaken."),
("Withstand","Withstood","Withstood","resistir","uizstand / uizstud","WITHSTAND=resistir, WITHSTOOD=resistí","I withstand pressure.","I withstood it.","I have withstood."),
("Undertake","Undertook","Undertaken","emprender","anderteik / anderteikn","UNDERTAKE=emprender, UNDERTOOK=emprendí","I undertake a task.","I undertook it.","I have undertaken."),
("Overthrow","Overthrew","Overthrown","derrocar","ouvrzrou / ouvrzru","OVERTHROW=derrocar, OVERTHREW=derrocó","I overthrow the plan.","I overthrew it.","I have overthrown."),
("Overwrite","Overwrote","Overwritten","sobrescribir","ouvrrait / ouvrrou","OVERWRITE=sobrescribir, OVERWROTE=sobrescribí","I overwrite files.","I overwrote it.","I have overwritten."),
("Bid","Bade/Bid","Bidden","pujar/ordenar","bid / beid / bidn","BID=pujar, BADE=pujó","I bid at auction.","I bade it.","I have bidden."),
("Bear","Bore","Born(e)","soportar","bear / boor / boorn","BEAR=soportar, BORE=soporté","I bear the pain.","I bore it.","I have borne."),
("Cling","Clung","Clung","aferrarse","kling / klang / klang","CLING=aferrarse, CLUNG=se aferró","I cling to it.","I clung to it.","I have clung."),
("Dwell","Dwelt","Dwelt","habitar","duel / duelt / duelt","DWELL=habitar, DWELT=habitó","I dwell here.","I dwelt here.","I have dwelt."),
("Overhear","Overheard","Overheard","oír por casualidad","ouvrjir / ouvrjerd","OVERHEAR=oír de paso, OVERHEARD=oí","I overhear them.","I overheard them.","I have overheard."),
("Oversee","Oversaw","Overseen","supervisar","ouvrsii / ouvrsoo","OVERSEE=supervisar, OVERSAW=supervisé","I oversee the team.","I oversaw it.","I have overseen."),
("Uphold","Upheld","Upheld","mantener/sostener","apjould / apjeld","UPHOLD=mantener, UPHELD=mantuve","I uphold the rules.","I upheld them.","I have upheld."),
("Forgo","Forwent","Forgone","renunciar","forgou / foruent / forgon","FORGO=renunciar, FORWENT=renuncié","I forgo dessert.","I forwent it.","I have forgone."),
("Outdo","Outdid","Outdone","superar","autdu / autdid / autdan","OUTDO=superar, OUTDID=superó","I outdo myself.","I outdid myself.","I have outdone."),
("Offset","Offset","Offset","compensar","ofset / ofset","OFFSET igual en las tres","I offset costs.","I offset it.","I have offset."),
("Stride","Strode","Stridden","caminar a zancadas","straid / stroud / stridn","STRIDE=caminar, STRODE=caminó","I stride along.","I strode along.","I have stridden."),
("Misunderstand","Misunderstood","Misunderstood","malentender","misanderstand / misanderstud","MISUNDERSTAND=malentender, MISUNDERSTOOD=malentendí","I misunderstand.","I misunderstood.","I have misunderstood."),
],
9: [
("Prove","Proved","Proven","demostrar","pruuv / pruuvd / pruuvn","PROVE=demostrar, PROVEN=probado","I prove it.","I proved it.","I have proven."),
("Saw","Sawed","Sawn","serrar","soo / sood / soon","SAW=serrar, SAWN=serrado","I saw wood.","I sawed it.","I have sawn."),
("Shave","Shaved","Shaven","afeitar","sheiv / sheivd / sheivn","SHAVE=afeitar, SHAVEN=afeitado","I shave daily.","I shaved.","I have shaven."),
("Shear","Sheared","Shorn","esquilar","shir / shird / shuorn","SHEAR=esquilar, SHORN=esquilado","I shear sheep.","I sheared them.","I have shorn."),
("Shed","Shed","Shed","derramar","shed / shed / shed","SHED igual en las tres","I shed tears.","I shed tears.","I have shed."),
("Shoe","Shod","Shod","herrar","shuu / shod / shod","SHOE=herrar, SHOD=herró","I shoe horses.","I shod it.","I have shod."),
("Slit","Slit","Slit","cortar","slit / slit / slit","SLIT igual en las tres","I slit it.","I slit it.","I have slit."),
("Stab","Stabbed","Stabbed","apuñalar","stab / stabd","STAB es regular, -ed","I stab it.","I stabbed it.","I have stabbed."),
("Stamp","Stamped","Stamped","sellar","stamp / stampt","STAMP es regular, -ed","I stamp it.","I stamped it.","I have stamped."),
("Stay","Stayed","Stayed","permanecer","stei / steid","STAY es regular, -ed","I stay home.","I stayed home.","I have stayed."),
("Stir","Stirred","Stirred","revolver","ster / sterd","STIR es regular, -ed","I stir the soup.","I stirred it.","I have stirred."),
("Stop","Stopped","Stopped","parar","stop / stopt","STOP es regular, -ed","I stop here.","I stopped here.","I have stopped."),
("Study","Studied","Studied","estudiar","stadi / stadid","STUDY es regular, -ied","I study English.","I studied.","I have studied."),
("Survive","Survived","Survived","sobrevivir","servaiv / servirvd","SURVIVE es regular, -d","I survive.","I survived.","I have survived."),
("Talk","Talked","Talked","hablar/charlar","took / tookt","TALK es regular, -ed","I talk a lot.","I talked.","I have talked."),
("Test","Tested","Tested","probar","test / testid","TEST es regular, -ed","I test it.","I tested it.","I have tested."),
("Try","Tried","Tried","intentar","trai / traid","TRY es regular, -ied","I try hard.","I tried.","I have tried."),
("Turn","Turned","Turned","girar","tern / ternd","TURN es regular, -ed","I turn left.","I turned left.","I have turned."),
("Use","Used","Used","usar","yus / yuzd","USE es regular, -d","I use it.","I used it.","I have used."),
("Wait","Waited","Waited","esperar","ueit / ueitid","WAIT es regular, -ed","I wait for you.","I waited.","I have waited."),
],
10: [
("Walk","Walked","Walked","caminar","uook / uookt","WALK es regular, -ed","I walk daily.","I walked.","I have walked."),
("Wash","Washed","Washed","lavar","uosh / uosht","WASH es regular, -ed","I wash dishes.","I washed them.","I have washed."),
("Wish","Wished","Wished","desear","uish / uisht","WISH es regular, -ed","I wish you luck.","I wished.","I have wished."),
("Wonder","Wondered","Wondered","preguntarse","wander / wanderd","WONDER es regular, -ed","I wonder why.","I wondered.","I have wondered."),
("Worry","Worried","Worried","preocuparse","uori / uorid","WORRY es regular, -ied","I worry a lot.","I worried.","I have worried."),
("Worship","Worshipped","Worshipped","adorar","uor ship","WORSHIP es regular, -ed","I worship it.","I worshipped it.","I have worshipped."),
("Believe","Believed","Believed","creer","biliiv / biliivd","BELIEVE es regular, -d","I believe you.","I believed.","I have believed."),
("Carry","Carried","Carried","llevar/cargar","kari / karid","CARRY es regular, -ied","I carry a bag.","I carried it.","I have carried."),
("Change","Changed","Changed","cambiar","cheind / cheindjd","CHANGE es regular, -d","I change my mind.","I changed.","I have changed."),
("Check","Checked","Checked","comprobar","chek / chekt","CHECK es regular, -ed","I check it.","I checked it.","I have checked."),
("Cheer","Cheered","Cheered","animar","chir / chird","CHEER es regular, -ed","I cheer you on.","I cheered.","I have cheered."),
("Clap","Clapped","Clapped","aplaudir","klap / klapt","CLAP es regular, -ed","I clap my hands.","I clapped.","I have clapped."),
("Collect","Collected","Collected","coleccionar","kolekt / kolektid","COLLECT es regular, -ed","I collect stamps.","I collected.","I have collected."),
("Compare","Compared","Compared","comparar","komper / komperd","COMPARE es regular, -d","I compare prices.","I compared.","I have compared."),
("Connect","Connected","Connected","conectar","konekt / konektid","CONNECT es regular, -ed","I connect them.","I connected.","I have connected."),
("Create","Created","Created","crear","krieit / krieitid","CREATE es regular, -d","I create art.","I created it.","I have created."),
("Decide","Decided","Decided","decidir","disaid / disaidid","DECIDE es regular, -d","I decide now.","I decided.","I have decided."),
("Deliver","Delivered","Delivered","entregar","deliver / delivert","DELIVER es regular, -ed","I deliver food.","I delivered it.","I have delivered."),
("Describe","Described","Described","describir","diskraib / diskraibd","DESCRIBE es regular, -d","I describe it.","I described it.","I have described."),
("Develop","Developed","Developed","desarrollar","develop / developd","DEVELOP es regular, -ed","I develop apps.","I developed it.","I have developed."),
],
}

VERBS_PER_LEVEL = 3

def sql_escape(s):
    if s is None or s == '-':
        return "NULL"
    return "'" + s.replace("'", "''") + "'"

def flat_verbs():
    """Aplana todos los verbos en orden (1..10 original) y los agrupa de a 3."""
    ordered = []
    for lvl in sorted(LEVELS.keys()):
        for v in LEVELS[lvl]:
            ordered.append(v)
    grouped = []
    for i in range(0, len(ordered), VERBS_PER_LEVEL):
        grouped.append(ordered[i:i + VERBS_PER_LEVEL])
    # Último grupo puede tener < 3 verbos; dejarlo tal cual (nivel final corto).
    return grouped

def gen_sql():
    groups = flat_verbs()
    n_levels = len(groups)
    lines = []
    lines.append("-- ============================================================")
    lines.append("-- Generado automáticamente. seed de ~200 verbos agrupados en")
    lines.append("-- niveles de 3 verbos NUEVOS cada uno (ACUMULATIVOS).")
    lines.append("-- Ejecutar DESPUÉS del INSERT de niveles (schema.sql).")
    lines.append("-- ============================================================")
    lines.append("")
    lines.append("insert into public.verbs (base_form, past, past_participle, spanish_meaning, pronunciation, memory_tip, example_present, example_past, example_participle, difficulty)")
    lines.append("values")
    rows = []
    vid = 0
    for lvl in groups:
        # difficulty = el nivel en el que se introduce este verbo
        for v in lvl:
            vid += 1
            base, past, pp, es, pron, tip, exp, expast, exppp = v
            rows.append("  (%s, %s, %s, %s, %s, %s, %s, %s, %s, %d)" % (
                sql_escape(base), sql_escape(past), sql_escape(pp), sql_escape(es),
                sql_escape(pron), sql_escape(tip), sql_escape(exp), sql_escape(expast),
                sql_escape(exppp), (vid - 1) // VERBS_PER_LEVEL + 1
            ))
    lines.append(",\n".join(rows) + ";")
    lines.append("")
    lines.append("-- Asociar a cada nivel todos los verbos hasta él (ACUMULATIVO):")
    lines.append("-- el nivel N repasa los de niveles anteriores (difficulty <= N)")
    lines.append("-- y añade sus 3 verbos nuevos.")
    lines.append("insert into public.level_verbs (level_id, verb_id)")
    lines.append("select l.id, v.id from public.levels l")
    lines.append("join public.verbs v on v.difficulty <= l.level_number;")
    return "\n".join(lines)

def gen_dart():
    groups = flat_verbs()
    lines = []
    lines.append("// GENERADO AUTOMÁTICAMENTE. No editar a mano.")
    lines.append("import 'package:verb_master/models/verb.dart';")
    lines.append("")
    lines.append("/// Copia local de verbos para modo sin conexión.")
    lines.append("class SeedVerbsFull {")
    lines.append("  SeedVerbsFull._();")
    lines.append("  static const List<Verb> all = [")
    vid = 0
    for lvl in groups:
        for v in lvl:
            vid += 1
            base, past, pp, es, pron, tip, exp, expast, exppp = v
            level_number = (vid - 1) // VERBS_PER_LEVEL + 1
            lines.append("    Verb(id: 'v%d', baseForm: %r, past: %r, pastParticiple: %r, spanishMeaning: %r, pronunciation: %r, memoryTip: %r, examplePresent: %r, examplePast: %r, exampleParticiple: %r, difficulty: %d, levelNumber: %d)," % (
                vid, base, past, pp, es, pron, tip, exp, expast, exppp,
                level_number, level_number
            ))
    lines.append("  ];")
    lines.append("}")
    return "\n".join(lines)

out_dir_sql = "supabase"
out_dir_dart = "lib/data/seed"
import os
os.makedirs(out_dir_sql, exist_ok=True)
os.makedirs(out_dir_dart, exist_ok=True)
open(os.path.join(out_dir_sql, "seed_verbs.sql"), "w", encoding="utf-8").write(gen_sql())
open(os.path.join(out_dir_dart, "seed_verbs_full.dart"), "w", encoding="utf-8").write(gen_dart())

groups = flat_verbs()
total = sum(len(g) for g in groups)
sizes = {}
for g in groups:
    sizes[len(g)] = sizes.get(len(g), 0) + 1
print("Verbos totales:", total)
print("Niveles totales:", len(groups))
print("Distribución por verbo/nivel:", sizes)
bases = set()
dup = []
for g in groups:
    for v in g:
        if v[0] in bases:
            dup.append(v[0])
        bases.add(v[0])
print("Duplicados base_form:", dup)
print("seed_verbs.sql y seed_verbs_full.dart generados.")
