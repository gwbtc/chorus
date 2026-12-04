::
::  chorus: peer-to-peer multiplayer agent harness
::
::    chorus keeps almost no state. what we publish, and what we
::    hear from the ships we poll, lives in the content store
::    wrapped around this agent; chorus types it on the way out
::    and on the way in, under the reserved topics in /sur/chorus.
::
/-  mcp, chorus, *content-routing, *content-store
/-  ka=kademlia-agent, bp=bounded-poke
/+  dbug, verb, cho=chorus, default-agent, slp=slip
/+  kad=kademlia, cr=content-routing, client=content-store-client
/+  kademlia-agent, content-routing-agent, content-discovery-agent
/+  content-store-agent, csl=content-store-agent-logic
::
|%
+$  card  card:agent:gall
::
::  how often we poll, and how often we renew our own listings;
::  the content store's records last a day
++  poll-every   ~m10
++  renew-every  ~h12
--
::
=|  state-0:chorus
=*  state  -
::
=<
%-  agent:content-store-agent
%-  agent:content-discovery-agent
%-  agent:content-routing-agent
%-  agent:kademlia-agent
%-  agent:dbug
^-  agent:gall
|_  =bowl:gall
+*  this  .
    def   ~(. (default-agent this %|) bowl)
    hc    ~(. ^hc bowl)
::
++  on-leave  on-leave:def
++  on-fail   on-fail:def
++  on-agent  on-agent:def
++  on-save   !>(state)
++  on-init   [tick:hc this]
::
++  on-load
  |=  old=vase
  ^-  (quip card _this)
  =/  saved  !<(versioned-state:chorus old)
  ::  relist reads our own shelf back through a scry into this agent.
  ::  gall is still installing us while +on-load runs, so that peek
  ::  comes back [~ ~], and a blocked scry cannot be caught by +mole:
  ::  the whole load event bails. that killed every |revive and every
  ::  kernel update on a ship running %chorus. do it one event later.
  ?-  -.saved
    %0  [(snoc tick:hc relist-later:hc) this(state saved)]
  ==
::
++  on-peek
  |=  =(pole knot)
  ^-  (unit (unit cage))
  ?+    pole
      (on-peek:def pole)
  ::
  ::  .^((list tool:mcp) %gx /=/chorus/=/mcp/tools/noun)
      [%x %mcp %tools ~]
    %-  some
    %-  some
    :-  %mcp-tools
    !>  ^-  (list tool:mcp)
    %+  turn
      .^  (list path)
          %ct
          (welp dek:hc /fil/mcp/tools)
      ==
    |=  pax=path
    !<(tool:mcp .^(vase %ca (welp dek:hc pax)))
  ::
  ::  .^((list resource:mcp) %gx /=/chorus/=/mcp/resources/noun)
      [%x %mcp %resources ~]
    %-  some
    %-  some
    :-  %mcp-resources
    !>  ^-  (list resource:mcp)
    %+  turn
      .^  (list path)
          %ct
          (welp dek:hc /fil/mcp/resources)
      ==
    |=  pax=path
    !<(resource:mcp .^(vase %ca (welp dek:hc pax)))
  ::
  ::  .^((list template:resource:mcp) %gx /=/chorus/=/mcp/templates/noun)
      [%x %mcp %templates ~]
    %-  some
    %-  some
    :-  %mcp-templates
    !>  ^-  (list template:resource:mcp)
    %+  turn
      .^  (list path)
          %ct
          (welp dek:hc /fil/mcp/templates)
      ==
    |=  pax=path
    !<(template:resource:mcp .^(vase %ca (welp dek:hc pax)))
  ::
  ::  a reserved topic, from us and every ship we poll, or from
  ::  one ship: the path may end with a @p. the shelf comes with
  ::  the nym of each ship on it
  ::  .^(view %gx /=/chorus/=/topic/rolodex/noun)
  ::  .^(view %gx /=/chorus/=/topic/mcp/tools/~zod/noun)
      [%x %topic rest=*]
    =/  pax=path  ;;(path rest.pole)
    ?~  pax
      [~ ~]
    =/  who=(unit ship)  (slaw %p (rear pax))
    =/  topic=(unit topic:chorus)
      (path-topic:cho [%chorus ?~(who pax (snip `path`pax))])
    ?~  topic
      [~ ~]
    ``(view:hc (folded:hc u.topic who))
  ::
  ::  what a ship published at any topic, reserved or not
  ::  .^((unit (cask)) %gx /=/chorus/=/heard/~zod/some/topic/noun)
      [%x %heard who=@ name=*]
    ``noun+!>((heard:hc (slav %p who.pole) ;;(path name.pole)))
  ::
  ::  the nyms of the ships we poll
  ::  .^(json %gx /=/chorus/=/polled/json)
      [%x %polled ~]
    :^  ~  ~  %json
    !>  ^-  json
    a+(turn ~(tap in polled) |=(who=ship s+(credit:hc who)))
  ::
  ::  the nym to credit a ship with, or null for a ship that
  ::  has none; see +author-nym
  ::  .^(json %gx /=/chorus/=/nym/(scot %p who)/json)
      [%x %nym who=@ ~]
    =/  nym  (author-nym:cho bowl (slav %p who.pole))
    ``json+!>(`json`?~(nym ~ s+u.nym))
  ::
  ::  a slip whose page we hold, credited to its author's nym
  ::  .^([path nym slip] %gx /=/chorus/=/cabinet/slip/notes/foo/noun)
      [%x %cabinet %slip pax=*]
    =/  pax=path  ;;(path pax.pole)
    =/  lef=(unit slip:chorus)
      (biff (~(get of index:hc) pax) whole:hc)
    ?~  lef
      [~ ~]
    :^  ~  ~  %chorus-slip
    !>  ^-  [path nym:chorus slip:chorus]
    [pax (credit:hc ship.u.lef) u.lef]
  ::
  ::  every slip under a path whose page we hold
  ::  .^(drawer %gx /=/chorus/=/cabinet/drawer/noun)
  ::  .^(drawer %gx /=/chorus/=/cabinet/drawer/notes/noun)
      [%x %cabinet %drawer pax=*]
    :^  ~  ~  %chorus-drawer
    !>  ^-  drawer:chorus
    =/  get  whole:hc
    =/  fat  (~(dip of index:hc) ;;(path pax.pole))
    =/  nyms  (credits:hc fat)
    %-  ~(gas of *drawer:chorus)
    %+  murn  ~(tap of fat)
    |=  [pax=path =stub:chorus]
    ^-  (unit [path whole:chorus])
    %+  bind  (get stub)
    |=(=slip:chorus [pax (~(got by nyms) ship.stub) slip])
  ::
  ::  every slip a ship lists under a path, and whether we
  ::  hold its page
  ::  .^((axal listed) %gx /=/chorus/=/cabinet/paths/noun)
      [%x %cabinet %paths pax=*]
    :^  ~  ~  %chorus-paths
    !>  ^-  (axal listed:chorus)
    =/  get  whole:hc
    =/  fat  (~(dip of index:hc) ;;(path pax.pole))
    =/  nyms  (credits:hc fat)
    |-
    ^-  (axal listed:chorus)
    :-  ?~  fil.fat
          ~
        `[(~(got by nyms) ship.u.fil.fat) u.fil.fat ?=(^ (get u.fil.fat))]
    (~(run by dir.fat) |=(kid=index:chorus ^$(fat kid)))
  ::
  ::  kademlia's diagnostics, as json
  ::  .^(json %gx /=/chorus/=/kademlia/summary/json)
      [%x %kademlia %summary ~]
    :^  ~  ~  %json
    !>  %-  en-summary:hc
    .^(summary:ka %gx (weld pyk:hc /~/kademlia/summary/noun))
  ::
      [%x %kademlia %settings ~]
    =/  set
      .^(settings:ka %gx (weld pyk:hc /~/kademlia/settings/noun))
    :^  ~  ~  %json
    !>  ^-  json
    %-  pairs:enjs:format
    :~  ['requestTimeout' s+(scot %dr request-timeout.set)]
        ['refreshInterval' s+(scot %dr refresh-interval.set)]
    ==
  ::
      [%x %kademlia %seeds ~]
    :^  ~  ~  %json
    !>  ^-  json
    :-  %a
    %+  turn
      .^((list @ux) %gx (weld pyk:hc /~/kademlia/seeds/noun))
    |=  id=@ux
    s+(credit:hc (~(node-to-ship kad kad-cfg:csl) id))
  ::
      [%x %kademlia %delivery ~]
    :^  ~  ~  %json
    !>  %-  en-delivery:hc
    .^  delivery-summary:bp
        %gx
        (weld pyk:hc /~/kademlia/delivery/noun)
    ==
  ==
::
++  on-watch
  |=  =(pole knot)
  ^-  (quip card _this)
  ?+  pole
    (on-watch:def pole)
  ::
  ::  every listing that changes on any shelf we hold
      [%updates ~]
    `this
  ::
  ::  every slip that lands in the cabinet
      [%cabinet ~]
    `this
  ::
  ::  slips that land in the cabinet except ours
      [%heard ~]
    `this
  ::
  ::  each of our publishes, as it settles
      [%published ~]
    `this
  ==
::
++  on-poke
  |=  [=mark =vase]
  ^-  (quip card _this)
  ?>  =(src our):bowl
  ?+    mark  (on-poke:def mark vase)
      %chorus-list
    =/  act  !<(list-action:chorus vase)
    =/  who=ship
      ?-  -.who.act
        %ship  ship.who.act
        %nym   (nym-ship:cho nym.who.act)
      ==
    ?:  =(our.bowl who)
      `this
    ?-    -.act
        %add
      ::  only a comet has a nym to credit its listings to
      ?.  =(%pawn (clan:title who))
        ~|  "{<dap.bowl>}: {<who>} is no comet"
        !!
      =.  polled  (~(put in polled) who)
      [[seed:hc (poll-ship:hc who)] this]
    ::
    ::  what we heard from the ship stays in the content
    ::  store, out of sight
        %remove
      =.  polled  (~(del in polled) who)
      [[seed:hc]~ this]
    ==
  ::
      %chorus-publish
    =/  act  !<(publish:chorus vase)
    =/  made  (make:hc resource.act)
    =/  =item:cho  item.made
    =/  old=shelf:chorus  (ours:hc -.item)
    =/  one=shelf:chorus  (stock:cho (bare:cho -.item) item)
    =/  pax=path  (grow-path:hc (item-key:cho item))
    :_  this
    ^-  (list card)
    %-  zing
    ^-  (list (list card))
    :~  ::  every slip grows its page, so that its fqsp resolves.
        ::  a private listing grows too, and a public listing
        ::  covers one we grew before it
        ?^  slip.made
          [%pass /grow %grow pax (page-of:slp u.slip.made)]~
        ?.  public.act
          [%pass /grow %grow pax (topic-mark:cho -.one) p.one]~
        ?.  (grew:hc pax)
          ~
        [%pass /grow %grow pax (topic-mark:cho -.item) p:(bare:cho -.item)]~
      ::
        ?:  public.act
          (zing (turn casks.made stow:hc))
        %+  turn  casks.made
        |=  cask=(cask)
        ^-  card
        [%pass /grow %grow (snoc pax (scot %uv (digest-cask:cr cask))) cask]
      ::
        ?.  public.act
          ~
        (put-shelf:hc (stock:cho (public:hc -.item) item))
      ::
        (tell:hc our.bowl old (stock:cho old item))
      ::
      ::  our own slip is whole from the start
        ?~  slip.made
          ~
        :_  ~
        :*  %give  %fact  ~[/updates /cabinet]  %chorus-update
            !>  ^-  update:chorus
            [%chorus-slip -.u.slip.made (credit:hc our.bowl) +.u.slip.made]
        ==
    ==
  ::
      %chorus-retract
    =/  act  !<(retract:chorus vase)
    =/  =topic:chorus  (retract-topic:cho act)
    =/  old=shelf:chorus  (ours:hc topic)
    =/  new=shelf:chorus  (strip:cho old act)
    ?:  =(old new)
      `this
    =/  pub=shelf:chorus  (public:hc topic)
    =/  cut=shelf:chorus  (strip:cho pub act)
    =/  pax=path  (grow-path:hc act)
    :_  this
    ^-  (list card)
    %-  zing
    ^-  (list (list card))
    :~  ?:  =(pub cut)
          ~
        (put-shelf:hc cut)
      ::
      ::  an empty shelf covers what we grew, and an empty
      ::  page a slip. the revisions under it stay, so a slip's
      ::  fqsp still resolves
        ?.  (grew:hc pax)
          ~
        ?:  ?=(%cabinet topic)
          [%pass /grow %grow pax %chorus-cabinet *cabinet:chorus]~
        [%pass /grow %grow pax (topic-mark:cho topic) p:(bare:cho topic)]~
      ::
        (tell:hc our.bowl old new)
    ==
  ::
      %chorus-seek
    =/  act  !<(seek:chorus vase)
    [(get:hc who.act topic.act) this]
  ::
  ::  ask for each page we lack under a drawer. the answers
  ::  come back below, at /page
      %chorus-fetch
    =/  act  !<(fetch:chorus vase)
    =/  had=(set digest)  digests:hc
    :_  this
    ^-  (list card)
    %-  zing
    %+  turn  indexes:hc
    |=  [who=ship =index:chorus]
    ^-  (list card)
    ?:  ?|  =(our.bowl who)
            &(!=(~ ships.act) !(~(has in ships.act) who))
        ==
      ~
    %-  zing
    %+  turn  ~(tap of (~(dip of index) drawer.act))
    |=  [pax=path =stub:chorus]
    ^-  (list card)
    ?:  (~(has in had) hax.stub)
      ~
    (get-page:hc stub)
  ::
      %content-store-result
    =/  notice  !<(content-store-notice vase)
    =*  result  result.notice
    ?+    reply-path.notice  `this
        [%stow @ ~]
      =/  ignored
        %+  warn:hc  ?=(%failed -.result)
        "could not store a cask: {<result>}"
      [(forget:hc i.t.reply-path.notice) this]
    ::
    ::  a publish settles once its records reach their replicas.
    ::  until then a ship that holds our last pointer answers a
    ::  poll with it
        [%put @ *]
      =/  ignored
        %+  warn:hc  ?=(%failed -.result)
        "could not publish {<`path`t.t.reply-path.notice>}: {<result>}"
      :_  this
      :_  (forget:hc i.t.reply-path.notice)
      :*  %give  %fact  ~[/published]  %chorus-update
          !>  ^-  update:chorus
          [%chorus-published t.t.reply-path.notice ?=(%put -.result)]
      ==
    ::
    ::  what a ship holds under a name. under a reserved topic
    ::  we vet the cask here, once, and drop the name and the
    ::  cask of one that fails, so it is never shown. a ship we
    ::  no longer poll is not heard
        [%get @ @ *]
      :_  this
      %+  weld  (forget:hc i.t.reply-path.notice)
      ^-  (list card)
      ?.  ?=(%get -.result)
        ~
      =/  who=ship  (slav %p i.t.t.reply-path.notice)
      =/  name=path  t.t.t.reply-path.notice
      =/  topic=(unit topic:chorus)  (path-topic:cho name)
      ?:  =(our.bowl who)
        ~
      ?~  topic
        ::  a page comes in by its fqsp alone, where we vet it
        ?.  =(%chorus-cabinet p.value.value.result)
          ~
        (evict:hc content.value.result)
      ::  the content store still shows us the last event's
      ::  names, so what we held is what we hold there now. a
      ::  digest we hold passed when it came in
      ?:  =(`content.value.result (~(get by names:hc) [who %chorus name]))
        ~
      =/  new=(unit shelf:chorus)
        (vet-shelf:cho who u.topic value.value.result)
      ?~  new
        =/  ignored
          (warn:hc & "{<who>} published a bad {<u.topic>}")
        ::  the content store takes both inside this event
        :_  (evict:hc content.value.result)
        %:  poke:client
          our.bowl
          dap.bowl
          (unname:client who %chorus name)
          /unname
        ==
      ?.  (~(has in polled) who)
        ~
      %^  tell:hc  who
        (fall (held:hc who u.topic) (bare:cho u.topic))
      u.new
    ::
    ::  a slip's page, fetched from its fqsp. the content store
    ::  checked it against the digest its author listed and keeps
    ::  it; we vet the slip here, once, and have the store forget
    ::  a page that fails, so a page the store holds passed
        [%page @ *]
      :_  this
      %+  weld  (forget:hc i.t.reply-path.notice)
      ^-  (list card)
      =/  fqsp=path  t.t.reply-path.notice
      ?.  ?=(%get -.result)
        =/  ignored
          (warn:hc & "could not fetch {<fqsp>}: {<result>}")
        ~
      =/  fin  (parse-fqsp:slp fqsp)
      =/  got=(unit slip:chorus)  (vet-page:slp fqsp value.value.result)
      ?.  &(?=(^ fin) ?=(^ got))
        =/  ignored  (warn:hc & "a bad page at {<fqsp>}")
        (evict:hc content.value.result)
      :_  ~
      :*  %give  %fact  ~[/updates /cabinet /heard]  %chorus-update
          !>  ^-  update:chorus
          :^  %chorus-slip
              (spot:cho our.bowl indexes:hc host.u.fin pax.u.fin)
            (credit:hc host.u.fin)
          u.got
      ==
    ==
  ==
::
++  on-arvo
  |=  [=wire =sign-arvo]
  ^-  (quip card _this)
  ?:  ?=([%relist ~] wire)
    ?.  ?=([%behn %wake *] sign-arvo)
      (on-arvo:def wire sign-arvo)
    [relist:hc this]
  ?.  ?=([%poll @ ~] wire)
    (on-arvo:def wire sign-arvo)
  ?.  ?=([%behn %wake *] sign-arvo)
    (on-arvo:def wire sign-arvo)
  :_  this
  ^-  (list card)
  %-  zing
  ^-  (list (list card))
  :~  tick:hc
      poll:hc
      ?.  =(0 (mod (slav %da i.t.wire) renew-every))
        ~
      renew:hc
  ==
--
::
|%
++  hc
  |_  =bowl:gall
  ::
  ::  the head of a scry into this agent
  ++  pyk
    ^-  path
    /(scot %p our.bowl)/[dap.bowl]/(scot %da now.bowl)
  ::
  ::  the head of a read from our desk
  ++  dek
    ^-  path
    /(scot %p our.bowl)/[q.byk.bowl]/(scot %da now.bowl)
  ::
  ::  the head of a scry into our own %grow namespace
  ++  fam
    ^-  path
    (weld pyk `path`[%$ ~.1 ~])
  ::
  ::  an operation id for the content store, fresh for each
  ::  thing we ask of it in one event
  ++  new-id
    |=  salt=path
    ^-  content-store-id
    (end 6 (shax (jam [eny.bowl salt])))
  ::
  ::  the digest each name last settled on, as the content
  ::  store holds them
  ++  names
    ^-  (map publisher-name digest)
    .^  (map publisher-name digest)
        %gx
        (weld pyk /~/content-store/names/noun)
    ==
  ::
  ::  the digest of every cask the content store holds
  ++  digests
    ^-  (set digest)
    .^  (set digest)
        %gx
        (weld pyk /~/content-store/digests/noun)
    ==
  ::
  ::  a cask the content store holds. the scry blocks on a
  ::  digest the store lacks, so ask +digests first
  ++  stored
    |=  content=digest
    ^-  (cask)
    .^  (cask)
        %gx
        (weld pyk /~/content-store/cask/(scot %uv content)/noun)
    ==
  ::
  ::  the cask a ship last published under a name, if we hold it
  ++  heard
    |=  [who=ship name=path]
    ^-  (unit (cask))
    =/  content=(unit digest)  (~(get by names) [who %chorus name])
    ?~  content
      ~
    (mole |.((stored u.content)))
  ::
  ::  have the content store forget a cask. it takes this
  ::  inside the event that sends it
  ++  evict
    |=  content=digest
    ^-  (list card)
    [(poke:client our.bowl dap.bowl (evict:client content) /evict)]~
  ::
  ::  a ship's shelf under a topic, if we hold one. we vet
  ::  another ship's cask when it comes in and drop the name of
  ::  one that fails, so a name the content store holds passed,
  ::  and a read only types
  ++  held
    |=  [who=ship =topic:chorus]
    ^-  (unit shelf:chorus)
    =/  got=(unit (cask))  (heard who (topic-path:cho topic))
    ?~  got
      ~
    (type-shelf:cho topic u.got)
  ::
  ::  every path under /chorus in our own %grow namespace
  ++  farm
    ^-  (list path)
    .^((list path) %gt (weld fam /chorus))
  ::
  ++  grew
    |=  pax=path
    ^-  ?
    (lien farm |=(had=path =(had pax)))
  ::
  ::  the revision the next %grow at a path will land at. a %w
  ::  scry on a path never grown blocks, so ask +grew first
  ++  next-rev
    |=  pax=path
    ^-  @ud
    ?.  (grew pax)
      1
    =/  las  .^(case %gw (weld fam pax))
    ?>  ?=(%ud -.las)
    +(p.las)
  ::
  ::  what we grew under a topic, read back from our own %grow
  ::  namespace: one shelf for each listing, empty if we took
  ::  the listing back. a listing grows one segment below its
  ::  topic, our bio at the topic itself. a slip grows its page
  ::  at any depth, and we list the page's slip
  ++  grown
    |=  =topic:chorus
    ^-  (list shelf:chorus)
    =/  top=path  (topic-path:cho topic)
    %+  murn  farm
    |=  pax=path
    ^-  (unit shelf:chorus)
    ?.  ?+  topic     =(top (snip pax))
          %rolodex    =(top pax)
          %cabinet    &(!=(top pax) =(top (scag (lent top) pax)))
        ==
      ~
    =/  val  .^(* %gx (weld fam pax))
    ?.  ?=(%cabinet topic)
      (type-shelf:cho topic [(topic-mark:cho topic) val])
    =/  kid=path  (slag (lent top) pax)
    =/  cab=(unit cabinet:chorus)  (mole |.(;;(cabinet:chorus val)))
    =/  got=(unit slip:chorus)  ?~(cab ~ (~(get of u.cab) kid))
    ?~  got
      ~
    `[%cabinet (~(put of *index:chorus) kid (stub-of:slp kid u.got))]
  ::
  ::  the whole slip a stub lists, if we hold its page: ours in
  ::  our farm, another ship's in the content store. the farm
  ::  and the store are read once for all the stubs we are asked
  ++  whole
    =/  far=(list path)  farm
    =/  had=(set digest)  digests
    |=  =stub:chorus
    ^-  (unit slip:chorus)
    ?.  =(our.bowl ship.stub)
      ?.  (~(has in had) hax.stub)
        ~
      (read-page:slp fqsp.stub (stored hax.stub))
    =/  pax=path  (weld (topic-path:cho %cabinet) (slag 9 fqsp.stub))
    ?.  (lien far |=(one=path =(one pax)))
      ~
    (read-page:slp fqsp.stub [%chorus-cabinet .^(* %gx (weld fam pax))])
  ::
  ::  a cabinet we published before slips left their shelf holds
  ::  whole slips, under the mark their pages keep. list it again
  ::  as stubs: each slip in it grew its page when we published it
  ++  relist
    ^-  (list card)
    =/  got=(unit (cask))
      (fall (mole |.((heard our.bowl (topic-path:cho %cabinet)))) ~)
    ?.  ?=([~ %chorus-cabinet *] got)
      ~
    =/  old=(unit cabinet:chorus)  (mole |.(;;(cabinet:chorus q.u.got)))
    ?~  old
      ~
    %-  put-shelf
    :-  %cabinet
    %-  ~(gas of *index:chorus)
    %+  turn  ~(tap of u.old)
    |=([pax=path =slip:chorus] [pax (stub-of:slp pax slip)])
  ::
  ::  our shelf under a topic as the content store holds it:
  ::  what we published to everyone
  ++  public
    |=  =topic:chorus
    ^-  shelf:chorus
    (fall (held our.bowl topic) (bare:cho topic))
  ::
  ::  our whole shelf under a topic: what we published, and
  ::  over it what we grew
  ++  ours
    |=  =topic:chorus
    ^-  shelf:chorus
    %+  roll  `(list item:cho)`(zing (turn (grown topic) items:cho))
    |:  [item=*item:cho all=(public topic)]
    (stock:cho all item)
  ::
  ::  every shelf we hold under a topic, ours first, from one
  ::  ship or from us and every ship we poll
  ++  shelves
    |=  [=topic:chorus who=(unit ship)]
    ^-  (list [ship shelf:chorus])
    %+  murn
      ?^  who
        [u.who]~
      [our.bowl ~(tap in (~(del in polled) our.bowl))]
    |=  him=ship
    ^-  (unit [ship shelf:chorus])
    ?:  =(our.bowl him)
      `[him (ours topic)]
    =/  got=(unit shelf:chorus)  (held him topic)
    ?~  got
      ~
    `[him u.got]
  ::
  ::  what the old state held under a topic
  ++  folded
    |=  [=topic:chorus who=(unit ship)]
    ^-  shelf:chorus
    (blend:cho our.bowl topic (shelves topic who))
  ::
  ++  index
    ^-  index:chorus
    =/  all=shelf:chorus  (folded %cabinet ~)
    ?>  ?=(%cabinet -.all)
    p.all
  ::
  ++  indexes
    ^-  (list [ship index:chorus])
    %+  turn  (shelves %cabinet ~)
    |=  [who=ship =shelf:chorus]
    ?>  ?=(%cabinet -.shelf)
    [who p.shelf]
  ::
  ::  the nym we credit a ship with. we poll comets alone, so
  ::  only our own ship can lack one, and goes by its @p
  ++  credit
    |=  who=ship
    ^-  nym:chorus
    (fall (author-nym:cho bowl who) (scot %p who))
  ::
  ::  the nym of every ship with a slip in an index, each
  ::  looked up once
  ++  credits
    |=  =index:chorus
    ^-  (map ship nym:chorus)
    %-  ~(gas by *(map ship nym:chorus))
    %+  turn
      ~(tap in (silt (turn ~(tap of index) |=([* =stub:chorus] ship.stub))))
    |=(who=ship [who (credit who)])
  ::
  ::  a shelf as a client sees it, with the nym of every ship
  ::  that has a listing on it
  ++  view
    |=  =shelf:chorus
    ^-  cage
    :-  %chorus-shelf
    !>  ^-  view:chorus
    :_  shelf
    %-  ~(gas by *(map ship nym:chorus))
    %+  turn
      ~(tap in (silt (turn (items:cho shelf) item-ship:cho)))
    |=(who=ship [who (credit who)])
  ::
  ::  publish a cask under a name and topic. the result comes
  ::  back to +on-poke at the reply path
  ++  put
    |=  [name=path cask=(cask) entries=@ud reply=path]
    ^-  (list card)
    =/  id  (new-id [%put name])
    %:  start:client
        our.bowl
        dap.bowl
        id
        dap.bowl
        [%put (scot %uv id) reply]
        %:  put:client
            id
            cask
            :-  `[%chorus name [%auto ~] ~]
            `[(turn name |=(a=@ta `@tas`a)) p.cask entries `@ud`now.bowl]
            ~
        ==
    ==
  ::
  ::  publish a cask by its digest alone
  ++  stow
    |=  cask=(cask)
    ^-  (list card)
    =/  id  (new-id /stow/(scot %uv (digest-cask:cr cask)))
    %:  start:client
        our.bowl
        dap.bowl
        id
        dap.bowl
        /stow/(scot %uv id)
        (put:client id cask unnamed:client ~)
    ==
  ::
  ++  put-shelf
    |=  =shelf:chorus
    ^-  (list card)
    %:  put
        (topic-path:cho -.shelf)
        [(topic-mark:cho -.shelf) p.shelf]
        (count:cho shelf)
        (topic-path:cho -.shelf)
    ==
  ::
  ::  ask for the page a stub lists, from the fqsp its author
  ::  grew it at
  ++  get-page
    |=  =stub:chorus
    ^-  (list card)
    =/  id  (new-id /page/(scot %uv hax.stub))
    %:  start:client
        our.bowl
        dap.bowl
        id
        dap.bowl
        (weld /page/(scot %uv id) fqsp.stub)
        %^  get-direct:client  id  hax.stub
        [%scry ship.stub (slag 1 fqsp.stub)]
    ==
  ::
  ::  ask for what a ship published under a name
  ++  get
    |=  [who=ship name=path]
    ^-  (list card)
    =/  id  (new-id [%get (scot %p who) name])
    %:  start:client
        our.bowl
        dap.bowl
        id
        dap.bowl
        [%get (scot %uv id) (scot %p who) name]
        (get-name:client id who %chorus name)
    ==
  ::
  ++  poll-ship
    |=  who=ship
    ^-  (list card)
    %-  zing
    %+  turn  topics:cho
    |=(=topic:chorus (get who (topic-path:cho topic)))
  ::
  ++  poll
    ^-  (list card)
    (zing (turn ~(tap in (~(del in polled) our.bowl)) poll-ship))
  ::
  ::  publish each of our shelves again, before its records lapse
  ++  renew
    ^-  (list card)
    %-  zing
    %+  turn
      (murn topics:cho |=(=topic:chorus (held our.bowl topic)))
    put-shelf
  ::
  ::  run +relist in the next event, once gall has finished
  ::  installing us (see +on-load)
  ++  relist-later
    ^-  card
    [%pass /relist %arvo %b %wait now.bowl]
  ::
  ::  one timer, at the next multiple of the poll interval, so
  ::  that setting it again replaces it
  ++  tick
    ^-  (list card)
    =/  next=@da  (mul +((div now.bowl poll-every)) poll-every)
    =/  =wire  /poll/(scot %da next)
    :~  [%pass wire %arvo %b %rest next]
        [%pass wire %arvo %b %wait next]
    ==
  ::
  ++  seed
    ^-  card
    :*  %pass  /seed
        %agent  [our.bowl dap.bowl]
        %poke  %kademlia-command
        !>(`command:ka`[%set-seeds ~(tap in (~(del in polled) our.bowl))])
    ==
  ::
  ++  warn
    |=  [bad=? =tape]
    ^-  ~
    ?.  bad
      ~
    ((slog leaf+"{<dap.bowl>}: {tape}" ~) ~)
  ::
  ++  forget
    |=  id=@ta
    ^-  (list card)
    =/  got=(unit @uv)  (slaw %uv id)
    ?~  got
      ~
    [(poke:client our.bowl dap.bowl [%forget u.got] /forget/[id])]~
  ::
  ::  tell clients what changed on one ship's shelf, credited
  ::  to its nym. slips go out at the paths they take in our
  ::  merged cabinet
  ++  tell
    |=  [who=ship old=shelf:chorus new=shelf:chorus]
    ^-  (list card)
    =/  all=(list [ship index:chorus])
      ?.  ?=(%cabinet -.new)
        ~
      :-  [who p.new]
      (skip indexes |=([him=ship *] =(him who)))
    %+  turn  (updates-of:cho (credit who) old new)
    |=  =update:chorus
    ^-  card
    =/  moved=(unit update:chorus)
      ?+    -.update  ~
          %chorus-slip-listed
        `update(path (spot:cho our.bowl all who path.update))
      ::
          %chorus-slip-discarded
        `update(path (spot:cho our.bowl all who path.update))
      ==
    ?~  moved
      [%give %fact ~[/updates] %chorus-update !>(update)]
    :*  %give  %fact
        ?:  =(our.bowl who)
          ~[/updates /cabinet]
        ~[/updates /cabinet /heard]
        %chorus-update
        !>(u.moved)
    ==
  ::
  ::  where a private listing grows: its topic, then its key
  ++  grow-path
    |=  =retract:chorus
    ^-  path
    %+  weld  (topic-path:cho (retract-topic:cho retract))
    ^-  path
    ?-  -.retract
      %bio                    ~
      %announcement           /(scot %da time.retract)
      %desk                   /[desk.retract]
      %mcp-tool               /(scot %t name.retract)
      %mcp-prompt             /(scot %t name.retract)
      %mcp-resource           /(scot %t uri.retract)
      %mcp-resource-template  /(scot %t uri-template.retract)
      %agent-skill            /(scot %t name.retract)
      %slip                   path.retract
    ==
  ::
  ::  read a source file, as clay serves it and as text
  ++  source
    |=  [=desk pax=path]
    ^-  [=vase cask=(cask)]
    =/  bek=path  /(scot %p our.bowl)/[desk]/(scot %da now.bowl)
    :-  .^(vase %ca (welp bek pax))
    [%hoon .^(@t %cx (welp bek pax))]
  ::
  ::  turn a resource into the item we list, the casks its
  ::  listing points at, and for a slip the slip itself
  ++  make
    |=  =resource:chorus
    ^-  [=item:cho casks=(list (cask)) slip=(unit [path slip:chorus])]
    =*  our  our.bowl
    ?-    -.resource
        %bio
      ?.  (lte (lent (trip bio.resource)) 256)
        ~|  "{<dap.bowl>}: bio must be 256 characters or less"
        !!
      [[%rolodex our bio.resource] ~ ~]
    ::
        %announcement
      ?.  (lte (lent (trip announcement.resource)) 256)
        ~|  "{<dap.bowl>}: announcement must be 256 characters or less"
        !!
      [[%announcements our now.bowl announcement.resource] ~ ~]
    ::
        %desk
      ?.  (lte (lent (trip desc.resource)) 256)
        ~|  "{<dap.bowl>}: desk description must be 256 characters or less"
        !!
      :_  [~ ~]
      :*  %desks  our  desk.resource  desc.resource
          .^(@uvI %cz /(scot %p our)/[desk.resource]/(scot %da now.bowl))
      ==
    ::
        %mcp-tool
      =/  src  (source desk.resource path.resource)
      =/  =tool:mcp  !<(tool:mcp vase.src)
      :_  [[cask.src]~ ~]
      :*  %mcp-tools  our
          [name.tool desc.tool parameters.tool required.tool]
          (digest-cask:cr cask.src)
      ==
    ::
        %mcp-prompt
      =/  src  (source desk.resource path.resource)
      =/  =prompt:mcp  !<(prompt:mcp vase.src)
      :_  [[cask.src]~ ~]
      :*  %mcp-prompts  our
          [name.prompt title.prompt desc.prompt arguments.prompt]
          (digest-cask:cr cask.src)
      ==
    ::
        %mcp-resource
      =/  src  (source desk.resource path.resource)
      =/  res=resource:mcp  !<(resource:mcp vase.src)
      :_  [[cask.src]~ ~]
      :*  %mcp-resources  our
          [uri.res name.res title.res desc.res]
          (digest-cask:cr cask.src)
      ==
    ::
        %mcp-resource-template
      =/  src  (source desk.resource path.resource)
      =/  tem=template:resource:mcp  !<(template:resource:mcp vase.src)
      :_  [[cask.src]~ ~]
      :*  %mcp-resource-templates  our
          [uri-template.tem name.tem title.tem desc.tem]
          (digest-cask:cr cask.src)
      ==
    ::
        %agent-skill
      ::  '' stands in for no compatibility field
      =/  =meta:skill:chorus
        =*  fm  frontmatter.skill.resource
        [name.fm description.fm (fall compatibility.fm '')]
      =/  err  (vet-skill-meta:cho meta)
      ?^  err
        ~|  "{<dap.bowl>}: {(trip u.err)}"
        !!
      =/  cask=(cask)  [%chorus-skill skill.resource]
      [[%skills our meta (digest-cask:cr cask)] [cask]~ ~]
    ::
        %slip
      =/  err  (vet-slip:slp path.resource txt.resource)
      ?^  err
        ~|  "{<dap.bowl>}: {(trip u.err)}"
        !!
      ::  we alone stamp a slip: its author, its time, and the
      ::  revision its fqsp names, which the %grow lands at
      =/  =slip:chorus
        :*  our  now.bowl
            %^  fqsp:slp  our
              (next-rev (weld (topic-path:cho %cabinet) path.resource))
            path.resource
            txt.resource
        ==
      :+  [%cabinet path.resource (stub-of:slp path.resource slip)]
        ~
      `[path.resource slip]
    ==
  ::
  ++  en-summary
    |=  sum=summary:ka
    ^-  json
    %-  pairs:enjs:format
    :~  ['self' s+(scot %ux self.sum)]
        ['seeds' (numb:enjs:format seeds.sum)]
        ['active' (numb:enjs:format active.sum)]
        ['pending' (numb:enjs:format pending.sum)]
        ['completed' (numb:enjs:format completed.sum)]
        ['refreshAt' ?~(refresh-at.sum ~ s+(scot %da u.refresh-at.sum))]
    ==
  ::
  ++  en-delivery
    |=  sum=delivery-summary:bp
    ^-  json
    %-  pairs:enjs:format
    :~  ['peers' (numb:enjs:format peers.sum)]
        ['active' (numb:enjs:format active.sum)]
        ['queuedResponses' (numb:enjs:format queued-responses.sum)]
        ['queuedRequests' (numb:enjs:format queued-requests.sum)]
        ['expired' (numb:enjs:format expired.sum)]
        ['overflowDropped' (numb:enjs:format overflow-dropped.sum)]
    ==
  --
--
