<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:math="http://www.w3.org/2005/xpath-functions/math"
    xmlns:ebb="http://newtfire.org/ebb/functions"
    xpath-default-namespace="http://www.tei-c.org/ns/1.0" exclude-result-prefixes="xs math ebb"
    version="3.0">
    <!-- Nixon tapes version of the chapterNets stage 2 stylesheet.
         NODES  = every person who SPEAKS (u/@who) or is MENTIONED (<persName>) in a transcript.
                  Orange = speaks (maybe also mentioned); teal = mentioned only.
                  Node size = spoken utterances + mentions.
         LINKS  = ONLY from a speaker to a person that speaker mentions: an arrow from A to B,
                  weighted by how many <persName>s for B appear inside A's utterances.
                  If A mentions B and B mentions A, you get two arrows, curved apart.
         A <persName> is matched to a person by @ref when present (#haldeman → HALDEMAN),
         otherwise by its text (Nixon → NIXON). -->

    <xsl:output method="html" html-version="5" indent="yes"/>

    <xsl:variable name="transcripts" as="document-node()+"
        select="collection('../transcripts/?select=*.xml')"/>

    <!-- Set to true() to ignore <persName> in editorial notes/paragraphs when counting
         mentions (affects the node sizes and table, never the links, which are always
         inside utterances). -->
    <xsl:param name="mentionsInUtterancesOnly" as="xs:boolean" select="false()"/>

    <!-- ===== Drawing constants ===== -->
    <xsl:variable name="maxR" as="xs:double" select="40"/>
    <xsl:variable name="minR" as="xs:double" select="8"/>
    <xsl:variable name="gap" as="xs:double" select="30"/>
    <xsl:variable name="minRing" as="xs:double" select="120"/>
    <xsl:variable name="labelRoom" as="xs:double" select="200"/>
    <xsl:variable name="maxStroke" as="xs:double" select="8"/>
    <xsl:variable name="bend" as="xs:double" select="0.18"/>

    <!-- ===== FUNCTIONS ===== -->

    <!-- Match key for a @who value: drop #, normalize space, upper-case. -->
    <xsl:function name="ebb:charKey" as="xs:string">
        <xsl:param name="who" as="xs:string"/>
        <xsl:sequence select="$who => replace('#', '') => normalize-space() => upper-case()"/>
    </xsl:function>

    <!-- Match key for a <persName>: its @ref if it has one, otherwise its text. -->
    <xsl:function name="ebb:nameKey" as="xs:string">
        <xsl:param name="p" as="element()"/>
        <xsl:sequence select="
                if ($p/@ref) then
                    ebb:charKey(string($p/@ref))
                else
                    ebb:charKey(string($p))"/>
    </xsl:function>

    <!-- Display form: "#nixon" → "Nixon" -->
    <xsl:function name="ebb:display" as="xs:string">
        <xsl:param name="name" as="xs:string"/>
        <xsl:variable name="clean" as="xs:string"
            select="$name => replace('#', '') => normalize-space()"/>
        <xsl:sequence select="upper-case(substring($clean, 1, 1)) || substring($clean, 2)"/>
    </xsl:function>

    <!-- The <persName> elements that count as mentions. The header cast list
         (listPerson, as in nixon388_17.xml) is excluded: those are not mentions. -->
    <xsl:function name="ebb:mentionElements" as="element()*">
        <xsl:param name="transcript" as="document-node()"/>
        <xsl:sequence select="
                $transcript//persName
                [not(ancestor::listPerson)]
                [not($mentionsInUtterancesOnly) or ancestor::u]"/>
    </xsl:function>

    <!-- One <person> per de-duplicated person (speaker and/or mentioned), biggest first.
         @count = utterances spoken, @mentions = times named, @name = display spelling. -->
    <xsl:function name="ebb:people" as="element()*">
        <xsl:param name="transcript" as="document-node()"/>
        <xsl:variable name="raw" as="element()*">
            <xsl:for-each select="$transcript//u/@who">
                <r kind="speak" key="{ebb:charKey(.)}" name="{normalize-space(replace(., '#', ''))}"
                />
            </xsl:for-each>
            <xsl:for-each select="ebb:mentionElements($transcript)">
                <r kind="mention" key="{ebb:nameKey(.)}" name="{normalize-space(.)}"/>
            </xsl:for-each>
        </xsl:variable>
        <xsl:for-each-group select="$raw" group-by="@key">
            <xsl:sort select="count(current-group())" order="descending"/>
            <xsl:variable name="spoken" select="current-group()[@kind = 'speak']"/>
            <xsl:variable name="mentioned" select="current-group()[@kind = 'mention']"/>
            <!-- prefer the spelling used in @who; fall back to how the name was written in the text -->
            <xsl:variable name="nameSource" select="
                    if (exists($spoken)) then
                        $spoken
                    else
                        $mentioned"/>
            <xsl:variable name="bestSpelling" as="xs:string">
                <xsl:for-each-group select="$nameSource" group-by="@name">
                    <xsl:sort select="count(current-group())" order="descending"/>
                    <xsl:if test="position() eq 1">
                        <xsl:sequence select="current-grouping-key()"/>
                    </xsl:if>
                </xsl:for-each-group>
            </xsl:variable>
            <person name="{ebb:display($bestSpelling)}" key="{current-grouping-key()}"
                count="{count($spoken)}" mentions="{count($mentioned)}"/>
        </xsl:for-each-group>
    </xsl:function>

    <!-- How many times does the speaker (keySpeaker) name the target (keyTarget) inside their own <u>s? -->
    <xsl:function name="ebb:mentionsOf" as="xs:integer">
        <xsl:param name="transcript" as="document-node()"/>
        <xsl:param name="keySpeaker" as="xs:string"/>
        <xsl:param name="keyTarget" as="xs:string"/>
        <xsl:sequence select="
                count($transcript//u[@who ! ebb:charKey(.) = $keySpeaker]
                //persName[ebb:nameKey(.) = $keyTarget])"/>
    </xsl:function>

    <!-- Builds the whole <svg> for one transcript. -->
    <xsl:function name="ebb:transcriptNetwork" as="element()">
        <xsl:param name="transcript" as="document-node()"/>
        <xsl:param name="people" as="element()*"/>

        <xsl:variable name="n" as="xs:integer" select="count($people)"/>
        <xsl:variable name="maxTotal" as="xs:double"
            select="max(($people ! (xs:double(@count) + xs:double(@mentions)), 1))"/>
        <xsl:variable name="arrowId" as="xs:string" select="'arrow-' || generate-id($transcript)"/>

        <xsl:variable name="ringR" as="xs:double" select="
                if ($n le 1) then
                    0
                else
                    max((($maxR * 2 + $gap) div (2 * math:sin(math:pi() div $n)), $minRing))"/>

        <xsl:variable name="nodes" as="element()*">
            <xsl:for-each select="$people">
                <xsl:variable name="theta"
                    select="-math:pi() div 2 + 2 * math:pi() * (position() - 1) div $n"/>
                <xsl:variable name="total" select="xs:double(@count) + xs:double(@mentions)"/>
                <node name="{@name}" key="{@key}" count="{@count}" mentions="{@mentions}"
                    kind="{if (xs:integer(@count) gt 0) then 'speaker' else 'mentioned'}"
                    theta="{$theta}"
                    r="{round(max(($minR, $maxR * math:sqrt($total div $maxTotal))), 2)}"
                    x="{round($ringR * math:cos($theta), 2)}"
                    y="{round($ringR * math:sin($theta), 2)}"/>
            </xsl:for-each>
        </xsl:variable>

        <!-- one directed link per ordered pair (speaker → mentioned) with at least one mention.
             The line starts at the speaker's circle edge and stops at the target's circle edge
             so the arrowhead is visible; it bows to the left of its direction of travel,
             so A→B and B→A separate instead of overlapping. -->
        <xsl:variable name="links" as="element()*">
            <xsl:for-each select="$nodes[xs:integer(@count) gt 0]">
                <xsl:variable name="a" select="."/>
                <xsl:for-each select="$nodes[@key ne $a/@key]">
                    <xsl:variable name="w" select="ebb:mentionsOf($transcript, $a/@key, @key)"/>
                    <xsl:if test="$w gt 0">
                        <xsl:variable name="ax" select="xs:double($a/@x)"/>
                        <xsl:variable name="ay" select="xs:double($a/@y)"/>
                        <xsl:variable name="bx" select="xs:double(@x)"/>
                        <xsl:variable name="by" select="xs:double(@y)"/>
                        <xsl:variable name="len"
                            select="math:sqrt(($bx - $ax) * ($bx - $ax) + ($by - $ay) * ($by - $ay))"/>
                        <xsl:variable name="ux" select="($bx - $ax) div $len"/>
                        <xsl:variable name="uy" select="($by - $ay) div $len"/>
                        <link from="{$a/@name}" to="{@name}" weight="{$w}"
                            sx="{round($ax + $ux * xs:double($a/@r), 2)}"
                            sy="{round($ay + $uy * xs:double($a/@r), 2)}"
                            ex="{round($bx - $ux * (xs:double(@r) + 4), 2)}"
                            ey="{round($by - $uy * (xs:double(@r) + 4), 2)}"
                            cx="{round(($ax + $bx) div 2 - $uy * $bend * $len, 2)}"
                            cy="{round(($ay + $by) div 2 + $ux * $bend * $len, 2)}"/>
                    </xsl:if>
                </xsl:for-each>
            </xsl:for-each>
        </xsl:variable>
        <xsl:variable name="maxWeight" as="xs:double"
            select="(max($links/@weight ! xs:double(.)), 1)[1]"/>

        <xsl:variable name="half" select="round($ringR + $maxR + $labelRoom)"/>

        <svg xmlns="http://www.w3.org/2000/svg" viewBox="{-$half} {-$half} {2 * $half} {2 * $half}"
            width="100%" font-family="sans-serif">
            <defs>
                <marker id="{$arrowId}" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="11"
                    markerHeight="11" markerUnits="userSpaceOnUse" orient="auto">
                    <path d="M0,0 L10,5 L0,10 z" fill="#2a9d8f"/>
                </marker>
            </defs>
            <!-- links first, so circles paint over any line ends -->
            <g fill="none" stroke="#2a9d8f" stroke-linecap="round">
                <xsl:for-each select="$links">
                    <xsl:variable name="w" select="xs:double(@weight)"/>
                    <path d="M {@sx} {@sy} Q {@cx} {@cy} {@ex} {@ey}"
                        stroke-width="{round(1.5 + ($maxStroke - 1.5) * $w div $maxWeight, 2)}"
                        stroke-opacity="{round(0.4 + 0.5 * $w div $maxWeight, 2)}"
                        marker-end="url(#{$arrowId})">
                        <title>
                            <xsl:value-of select="
                                    @from || ' mentions ' || @to || ': ' || @weight || (if (xs:integer(@weight) eq 1) then
                                        ' time'
                                    else
                                        ' times')"/>
                        </title>
                    </path>
                </xsl:for-each>
            </g>
            <g>
                <xsl:for-each select="$nodes">
                    <xsl:variable name="theta" select="xs:double(@theta)"/>
                    <xsl:variable name="cos" select="math:cos($theta)"/>
                    <xsl:variable name="push" select="$ringR + xs:double(@r) + 10"/>
                    <xsl:variable name="label" select="
                            if (@kind = 'mentioned') then
                                @name || ' (mentioned ×' || @mentions || ')'
                            else
                                if (xs:integer(@mentions) gt 0) then
                                    @name || ' (' || @count || ' spoken, ' || @mentions || ' mentioned)'
                                else
                                    @name || ' (' || @count || ')'"/>
                    <circle cx="{@x}" cy="{@y}" r="{@r}"
                        fill="{if (@kind = 'mentioned') then '#4fa3a5' else '#d9822b'}"
                        stroke="white" stroke-width="2">
                        <title>
                            <xsl:value-of select="$label"/>
                        </title>
                    </circle>
                    <text font-size="14" x="{if ($n le 1) then 0 else round($push * $cos, 2)}"
                        y="{if ($n le 1) then xs:double(@r) + 22 else round($push * math:sin($theta) + 5, 2)}"
                        text-anchor="{if ($n le 1) then 'middle'
                                      else if ($cos gt 0.2) then 'start'
                                      else if ($cos lt -0.2) then 'end' else 'middle'}">
                        <xsl:value-of select="$label"/>
                    </text>
                </xsl:for-each>
            </g>
        </svg>
    </xsl:function>

    <!-- ===== MAIN TEMPLATE ===== -->
    <xsl:template match="/">
        <html>
            <head>
                <title>Nixon Transcript Networks</title>
                <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
                <link rel="stylesheet" type="text/css" href="./style.css"/>
            </head>
            <body>
                <div class="container">
                    <h1>Who mentions who in each conversation?</h1>
                    <p class="legend">Orange circles speak in the conversation; teal circles are
                        only mentioned. An arrow runs from a speaker to each person that speaker
                        names, and thicker arrows mean more mentions.</p>

                    <xsl:for-each select="$transcripts">
                        <!-- oldest first; the 388-17 file has no @when, so it sorts to the top -->
                        <xsl:sort select="string((descendant::recording/date/@when)[1])"/>

                        <xsl:variable name="currentTranscript" as="document-node()"
                            select="current()"/>
                        <xsl:variable name="people" as="element()*"
                            select="ebb:people($currentTranscript)"/>
                        <xsl:variable name="convoNum" as="xs:string" select="
                                (descendant::titleStmt/title)[1] => replace('Conversation Number ', '')
                                => replace('Encoded translation of Nixon Tape number ', '')"/>
                        <div class="chapterData">
                            <h2>Conversation <xsl:value-of select="$convoNum"/></h2>
                            <xsl:if test="(descendant::recording/date)[1]">
                                <p>
                                    <xsl:value-of
                                        select="(descendant::recording/date)[1] => normalize-space()"
                                    />
                                </p>
                            </xsl:if>
                            <section class="summaryChart">
                                <p>People in this conversation: <xsl:value-of
                                        select="count($people)"/> (<xsl:value-of
                                        select="count($people[xs:integer(@count) gt 0])"/>
                                    speaking)</p>
                                <table>
                                    <tr>
                                        <th>Person</th>
                                        <th>Number of <code>u/@who</code> appearances</th>
                                        <th>Number of <code>persName</code> mentions</th>
                                    </tr>
                                    <xsl:for-each select="$people">
                                        <tr>
                                            <td>
                                                <xsl:value-of select="@name"/>
                                            </td>
                                            <td>
                                                <xsl:value-of select="@count"/>
                                            </td>
                                            <td>
                                                <xsl:value-of select="@mentions"/>
                                            </td>
                                        </tr>
                                    </xsl:for-each>
                                </table>
                            </section>
                            <div class="svg-flex">
                                <figure class="svg">
                                    <xsl:sequence
                                        select="ebb:transcriptNetwork($currentTranscript, $people)"
                                    />
                                </figure>

                            </div>
                        </div>
                    </xsl:for-each>
                </div>
            </body>
        </html>
    </xsl:template>

</xsl:stylesheet>
