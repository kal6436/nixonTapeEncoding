<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:ebb="http://newtfire.org/ebb/functions"
    xpath-default-namespace="http://www.tei-c.org/ns/1.0" xmlns:cbml="http://www.cbml.org/ns/1.0"
    xmlns="http://www.w3.org/1999/xhtml" exclude-result-prefixes="#all" version="3.0">

    <!-- ==================================================================
         ONE LONG PAGE: table of contents, then for each transcript a row with
           LEFT:  data table + network SVG   (mode="data")
           RIGHT: reading view               (mode="reading")

         This stylesheet has THREE MODES, each in its own labeled section below:
           mode="toc"      one table-of-contents row per transcript
           mode="data"     the summary table + SVG (built by functions in
                           nixonNets-functions.xsl; edit the network THERE)
           mode="reading"  the reading view  ← add your links / references HERE
         ================================================================== -->

    <xsl:include href="nixonNets-functions.xsl"/>

    <xsl:output method="xhtml" html-version="5" omit-xml-declaration="yes" include-content-type="no"
        indent="yes"/>

     <xsl:variable name="reference" as="document-node()" select="document('../transcripts/metaInfo/nixonReference.xml')"/>
    <xsl:variable name="nixonColl" as="document-node()+"
        select="collection('../transcripts/?select=*.xml')[base-uri(.) ! not(contains(., 'TEMPLATE'))]"/>
      <!-- ebb: We just excluded the TEMPLATE file from processing and causing output problems.  -->

    <!-- Sorted ONCE, oldest first, and used for the TOC and the rows alike, so the
         table of contents and the page are always in the same order.
         (A transcript with no recording/date/@when sorts to the top.) -->
    <xsl:variable name="transcripts" as="element(TEI)+">
        <xsl:perform-sort select="$nixonColl/TEI">
            <xsl:sort select="string((descendant::recording/date/@when)[1])"/>
        </xsl:perform-sort>
    </xsl:variable>

    <!-- ************************************************* -->
    <!-- PAGE SHELL                                        -->
    <!-- ************************************************* -->
    <xsl:template match="/">
       <xsl:result-document href="../docs/transcripts.html">
           <!-- ebb and mrp: This outputs just ONE HTML file for all the transcripts, but links down to
           each one on the same page. If you want to change this to output each on its own new page,
           move xsl:result document + all the HTML file set up over to the template matching on TEI. -->
           <html>
            <head>
                <title>Nixon Transcripts All on One Page</title>
                <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
                <link rel="stylesheet" type="text/css" href="style.css"/>
                <script src="https://kit.fontawesome.com/a9792f4538.js" crossorigin="anonymous"></script>
                <script src="script.js"></script>
            </head>
            <body>
                <nav>
                    <div class="branding">Nixon Tape Encoding</div>
                    <hr/>
                    <div class="nav">
                        <a href="index.html">Home</a>
                        <a href="about.html">About</a>
                        <a href="transcripts.html">Transcripts + Viz</a>
                        <a href="reference.html">Reference</a>
                    </div>
                </nav>
                <hr/>
                <section id="toc">
                    <h2>Contents</h2>
                    <table>
                        <tr>
                            <th>Conversation Number</th>
                            <th>Date</th>
                            <th>Participants</th>
                        </tr>
                        <xsl:apply-templates select="$transcripts" mode="toc"/>
                    </table>
                </section>

                <p class="legend">In each network: orange circles speak in the conversation;
                    teal circles are only mentioned. An arrow runs from a speaker to each person
                    that speaker names, and thicker arrows mean more mentions.</p>

                <!-- One row per transcript: data on the left, reading view on the right. -->
                <xsl:for-each select="$transcripts">
                    <div class="transcriptRow" id="{ebb:convoId(.)}">
                        <h2>Conversation <xsl:value-of select="ebb:convoNum(.)"/></h2>
                        <xsl:if test="(descendant::recording/date)[1]">
                            <p class="convoDate">
                                <xsl:value-of select="(descendant::recording/date)[1] => normalize-space()"/>
                            </p>
                        </xsl:if>
                        <div class="flex">
                            <section class="data">
                                <xsl:apply-templates select="." mode="data"/>
                            </section>
                            <section class="readingView">
                                <button onclick="topFunction()" id="toTopBtn" title="Go to top">Back to Top</button>
                                <xsl:apply-templates select="." mode="reading"/>
                            </section>
                        </div>
                    </div>
                </xsl:for-each>

                <footer>
                    <div><span class="branding">
                            Nixon Tape Encoding
                    </span>
                        <span class="github">
                            <a href="https://github.com/kal6436/nixonTapeEncoding/"><i class="fa fa-github"></i> Github Repository</a>
                        </span>
                        <span class="copyright">
                            This work is marked <a href="https://creativecommons.org/publicdomain/zero/1.0/">CC0 1.0</a><img src="https://mirrors.creativecommons.org/presskit/icons/cc.svg" alt="" style="max-width: 1em;max-height:1em;margin-left: .2em;"/><img src="https://mirrors.creativecommons.org/presskit/icons/zero.svg" alt="" style="max-width: 1em;max-height:1em;margin-left: .2em;"/>
                        </span>
                        <span class="disclosure">
                            <a href="https://www.aihonestybadge.com" target="_blank" rel="noopener"><img src="https://www.aihonestybadge.com/badges/ai-assisted-small.svg" alt="AI Assisted" height="20"/></a>
                        </span>
                    </div>
                    <div class="footerNav">
                        <p class="highlight">Navigation</p>
                        <a href="index.html">Home</a>
                        <a href="index.html">About</a>
                        <a href="index.html">Transcripts</a>
                        <a href="index.html">Data</a>
                    </div>
                </footer>
            </body>
        </html></xsl:result-document>
    </xsl:template>

    <!-- ************************************************* -->
    <!-- MODE "toc": table of contents                     -->
    <!-- ************************************************* -->

    <xsl:template match="TEI" mode="toc">
        <tr>
            <td>
                <a href="#{ebb:convoId(.)}">
                    <xsl:text>Conversation </xsl:text>
                    <xsl:value-of select="ebb:convoNum(.)"/>
                </a>
            </td>
            <td>
                <xsl:value-of select="(descendant::recording/date/@when)[1]"/>
            </td>
            <td>
                <!-- each speaker once, alphabetized, then joined -->
                <xsl:value-of
                    select="descendant::u/@who ! replace(., '#', '') => distinct-values() => sort() => string-join(', ')"/>
            </td>
        </tr>
    </xsl:template>

    <!-- ************************************************* -->
    <!-- MODE "data": summary table + network SVG          -->
    <!-- The counting and drawing happen in the functions  -->
    <!-- in nixonNets-functions.xsl.                       -->
    <!-- ************************************************* -->

    <xsl:template match="TEI" mode="data">
        <xsl:variable name="people" as="element()*" select="ebb:people(.)"/>
        <p>People in this conversation: <xsl:value-of select="count($people)"/>
            (<xsl:value-of select="count($people[xs:integer(@count) gt 0])"/> speaking)</p>
        <table>
            <tr>
                <th>Person</th>
                <th>Number of <code>u/@who</code> appearances</th>
                <th>Number of <code>persName</code> mentions</th>
            </tr>
            <xsl:for-each select="$people">
                <tr>
                    <td><xsl:value-of select="@name"/></td>
                    <td><xsl:value-of select="@count"/></td>
                    <td><xsl:value-of select="@mentions"/></td>
                </tr>
            </xsl:for-each>
        </table>
        <figure class="svg">
            <xsl:sequence select="ebb:transcriptNetwork(., $people)"/>
        </figure>
    </xsl:template>

    <!-- ######################################################### -->
    <!-- ######################################################### -->
    <!-- MODE "reading": THE READING VIEW                          -->
    <!-- ✎ Edit here to add links, references, speaker labels...   -->
    <!--   Every template in this section must say mode="reading", -->
    <!--   and every xsl:apply-templates inside it must too.       -->
    <!-- ######################################################### -->
    <!-- ######################################################### -->

    <!-- Anything without its own reading-mode template just outputs its text
         (the same as XSLT's built-in behavior, stated here so it's visible). -->
    <xsl:mode name="reading" on-no-match="text-only-copy"/>

    <!-- Start at the transcript's <text>, so the teiHeader (title, editor,
         publication info) is NOT dumped into the reading view. -->
    <xsl:template match="TEI" mode="reading">
        <div class="transcript">
            <xsl:apply-templates select="text" mode="reading"/>
            <!-- PDF link -->
            <a href="rawTranscripts/{base-uri() ! tokenize(., '/')[last()] ! substring-before(., '_nixonTrans.xml')}.pdf">PDF transcript</a>
        </div>
    </xsl:template>

    <xsl:template match="note" mode="reading">
        <span class="note">
            <xsl:apply-templates mode="reading"/>
        </span>
    </xsl:template>

    <xsl:template match="u" mode="reading">
                <p><span class="spkr" title="{$reference//person[@xml:id = current()/@who ! substring-after(., '#')] ! normalize-space()}">
                        <xsl:value-of select="@who ! substring-after(., '#') ! upper-case(.)"/>: </span>
                   <span class="tr">
                       <xsl:apply-templates mode="reading"/></span>
                </p>
    </xsl:template>

   
    <xsl:template match="persName|placeName|orgName" mode="reading">
       <span class="mention"> <a href="reference.html#{substring-after(@ref, '#')}">
            <xsl:apply-templates mode="reading"/>
        </a></span>
    </xsl:template>
 

    <!-- ######################## end of reading view ############ -->

</xsl:stylesheet>
