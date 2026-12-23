/* ku1_sqlite.c - forthgraph KU1 probe, Arm A
 * pForth custom C glue wrapping the sqlite3 C API (probe-grade).
 * Compiled into pForth via the -DPF_USER_CUSTOM mechanism: the stock
 * csrc/pfcustom.c compiles EMPTY when PF_USER_CUSTOM is defined, and
 * this file provides CustomFunctionTable + CompileCustomFunctions.
 *
 * Fail-loud contract (corrections-log lesson: no silent zeros):
 *   SQL.OPEN   ( zpath flags -- db | 0 )  0 = open failed, Forth MUST abort
 *   SQL.EXEC   ( db zsql -- rc )          raw sqlite rc, Forth MUST check
 *   SQL.QRY1   ( db zsql buf -- rc )      rc=100 SQLITE_ROW on success,
 *                                         first column of first row written
 *                                         to buf as NUL-terminated text
 *                                         (max 255 chars); error rc
 *                                         otherwise; stmt always finalized
 *   SQL.CLOSE  ( db -- rc )
 *   SQL.ERRMSG ( db -- zaddr )            sqlite3_errmsg, print with ZTYPE
 * Flags: 1=READONLY 2=READWRITE 4=CREATE (SQLITE constants).
 */

#include "pf_all.h"
#include <string.h>
#include <sqlite3.h>

static cell_t SqlOpen( cell_t zPath, cell_t flags )
{
    sqlite3 *db = NULL;
    int rc = sqlite3_open_v2( (const char *) zPath, &db, (int) flags, NULL );
    if( rc != SQLITE_OK )
    {
        if( db ) (void) sqlite3_close( db );
        return 0;   /* fail loud: caller must abort on 0 */
    }
    return (cell_t) db;
}

static cell_t SqlExec( cell_t db, cell_t zSql )
{
    char *errmsg = NULL;
    int rc = sqlite3_exec( (sqlite3 *) db, (const char *) zSql,
                           NULL, NULL, &errmsg );
    if( errmsg ) sqlite3_free( errmsg );
    return (cell_t) rc;
}

static cell_t SqlQry1( cell_t db, cell_t zSql, cell_t buf )
{
    sqlite3_stmt *stmt = NULL;
    int rc = sqlite3_prepare_v2( (sqlite3 *) db, (const char *) zSql,
                                -1, &stmt, NULL );
    if( rc != SQLITE_OK || stmt == NULL ) return (cell_t) rc;
    rc = sqlite3_step( stmt );
    if( rc == SQLITE_ROW )
    {
        const unsigned char *txt = sqlite3_column_text( stmt, 0 );
        char *dst = (char *) buf;
        if( txt )
        {
            strncpy( dst, (const char *) txt, 255 );
            dst[255] = '\0';
        }
        else
        {
            dst[0] = '\0';   /* NULL column -> honest empty */
        }
    }
    (void) sqlite3_finalize( stmt );
    return (cell_t) rc;
}

static cell_t SqlClose( cell_t db )
{
    return (cell_t) sqlite3_close( (sqlite3 *) db );
}

static cell_t SqlErrmsg( cell_t db )
{
    return (cell_t) sqlite3_errmsg( (sqlite3 *) db );
}

/* Step 2: CustomFunctionTable (name fixed, used by the kernel) */
CFunc0 CustomFunctionTable[] =
{
    (CFunc0) SqlOpen,
    (CFunc0) SqlExec,
    (CFunc0) SqlQry1,
    (CFunc0) SqlClose,
    (CFunc0) SqlErrmsg
};

/* Step 3: compile the Forth glue words (name, index, mode, numparams) */
#if (!defined(PF_NO_INIT)) && (!defined(PF_NO_SHELL))
Err CompileCustomFunctions( void )
{
    Err err;
    err = CreateGlueToC( "SQL.OPEN",   0, C_RETURNS_VALUE, 2 );
    if( err < 0 ) return err;
    err = CreateGlueToC( "SQL.EXEC",   1, C_RETURNS_VALUE, 2 );
    if( err < 0 ) return err;
    err = CreateGlueToC( "SQL.QRY1",   2, C_RETURNS_VALUE, 3 );
    if( err < 0 ) return err;
    err = CreateGlueToC( "SQL.CLOSE",  3, C_RETURNS_VALUE, 1 );
    if( err < 0 ) return err;
    err = CreateGlueToC( "SQL.ERRMSG", 4, C_RETURNS_VALUE, 1 );
    if( err < 0 ) return err;
    return 0;
}
#else
Err CompileCustomFunctions( void ) { return 0; }
#endif
