<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:math="http://www.w3.org/2005/xpath-functions/math"
    xmlns:ebb="http://newtfire.org/ebb/functions"
    xpath-default-namespace="http://www.tei-c.org/ns/1.0"
    xmlns="http://www.w3.org/1999/xhtml"
    exclude-result-prefixes="#all"
    version="3.0">
    
    <xsl:output method="xhtml" html-version="5"
        omit-xml-declaration="yes" include-content-type="no"
        indent="yes"/>
    
    <xsl:variable name="reference" as="document-node()"
        select="document('../transcripts/metaInfo/nixonReference.xml')"/>
    
    <xsl:template match="/">
        <xsl:result-document href="../docs/reference.html">
            <html>
                <head>
                    <title>Reference</title>
                    <meta charset="UTF-8"/>
                    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
                    <link rel="stylesheet" type="text/css" href="style.css"/>
                    <script src="script.js"></script>
                    <script src="https://kit.fontawesome.com/a9792f4538.js" crossorigin="anonymous"></script>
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
                    
                    <section class="content">
                        <button onclick="topFunction()" id="toTopBtn" title="Go to top">Back to Top</button>
                        
                        <h1>Reference</h1>
                   
                   <xsl:apply-templates select="$reference//listPerson[@type='transcripts']"/>
                         
                       <xsl:apply-templates select="$reference//listOrg"/>
                            
                        <xsl:apply-templates select="$reference//listPlace"/>
                        
                        
                        <!-- Reference content-->
                        
                    </section>
                    
                    
                    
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
            </html>
        </xsl:result-document>
    </xsl:template>
    
  <xsl:template match="listPerson[@type='transcripts']">
      <h2>People</h2>
      <div class ="people">
          
         <xsl:apply-templates select="person"/>
      </div>
      
  </xsl:template>
    
    
    
    
    
    <xsl:template match="person">
        <div class ="person" id="{@xml:id}">
            <h3>
                <xsl:value-of select="persName"/>
            </h3>
            <p>
                <xsl:value-of select="occupation"/>
            </p>
            <xsl:apply-templates select="note"/>
            <xsl:apply-templates select="ref"/>
        </div>
        
    </xsl:template>
    
    <xsl:template match="ref">
        <p>
            <a href="{@target}">
                <xsl:value-of select="."/>
            </a>
        </p>
    </xsl:template>
    
    <xsl:template match="note">
        
        
        <p class="note">
            <xsl:apply-templates/>
        </p>
          
        
    </xsl:template>
    
    
      
    
    
    <xsl:template match="listOrg">
        <h2>Organizations</h2>
        <div class="organizations">
            <xsl:apply-templates select="org"/>
        </div>
        
    </xsl:template>
    
    
    <xsl:template match="org">
      <div class="organization" id="{@xml:id}">
        <h3> 
        <xsl:value-of select="orgName"/>
        </h3>
          <xsl:apply-templates select="note"/>
          <xsl:apply-templates select="ref"/>
        </div>
    </xsl:template>
    
    
    
    <xsl:template match="listPlace">
        <h2>Places</h2>
        <div class="places">
            <xsl:apply-templates select="place"/>
            
        </div>
        
    </xsl:template>
    
    <xsl:template match="place">
        <div class="place" id="{@xml:id}">
        <h3>
        <xsl:value-of select="placeName"/>
        </h3>
            <xsl:apply-templates select="note"/>
            <xsl:apply-templates select="ref"/>
        </div>
    </xsl:template>
    
    <!-- Reference templates  -->
    
</xsl:stylesheet>